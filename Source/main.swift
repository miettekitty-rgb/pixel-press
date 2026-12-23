import Cocoa
import Security
final class Handle: @unchecked Sendable {
 let lock=NSLock()
 var cancelled=false
 var abort:(()->Void)?
 func cancel(){lock.lock();defer{lock.unlock()};cancelled=true;abort?()}
 func begin(_ stop:@escaping ()->Void,_ start:()throws->Void)throws{
 lock.lock();defer{lock.unlock()}
 if cancelled{throw CancellationError()}
 abort=stop;try start()
 }
}
func credential(_ op:String,_ name:String,_ key:String)throws->String{
 guard ["DeepSeek","Gemini"].contains(name) else{throw CancellationError()}
 var q:Map=[kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"app.pixelpress.studio.models",kSecAttrAccount as String:name]
 var status:OSStatus
 if op=="store" {
 guard !key.isEmpty else{throw CancellationError()}
 let data:Map=[kSecValueData as String:Data(key.utf8)]
 status=SecItemUpdate(q as CFDictionary,data as CFDictionary)
 if status==errSecItemNotFound{q.merge(data){_,b in b};status=SecItemAdd(q as CFDictionary,nil)}
 }else if op=="remove"{
 status=SecItemDelete(q as CFDictionary)
 if status==errSecItemNotFound{return ""}
 }else{
 q[kSecReturnData as String]=true
 var result:CFTypeRef?
 status=SecItemCopyMatching(q as CFDictionary,&result)
 if status==errSecSuccess,let d=result as? Data{return String(decoding:d,as:UTF8.self)}
 if status==errSecItemNotFound{return ""}
 }
 guard status==errSecSuccess else{throw NSError(domain:"Studio",code:Int(status),userInfo:[NSLocalizedDescriptionKey:"钥匙串操作失败 (\(status))"])}
 return ""
}
import UniformTypeIdentifiers
import WebKit
typealias Map = [String:Any]
class Studio:NSObject, WKScriptMessageHandlerWithReply, NSApplicationDelegate {
 var batch:URL?
 func local(_ op:String,_ p:String,_ m:[String:String])throws->String{
 let fm=FileManager.default
 func invalid()->NSError{NSError(domain:"Studio",code:1,userInfo:[NSLocalizedDescriptionKey:"无法读取图片或导出目录"])}
 if op=="Folder"{
 let panel=NSOpenPanel();panel.canChooseFiles=false;panel.canChooseDirectories=true;panel.canCreateDirectories=true
 guard panel.runModal() == .OK,let root=panel.url else{return ""}
 let folder=root.appendingPathComponent("像素编辑部-"+String(UUID().uuidString.prefix(8)))
 try fm.createDirectory(at:folder,withIntermediateDirectories:false)
 batch=folder;return folder.lastPathComponent
 }
 if op=="Finish"{batch=nil;return ""}
 if op=="Page"{
 guard let dir=batch,let number=Int(m["page"] ?? ""),let data=Data(base64Encoded:p) else{throw invalid()}
 try data.write(to:dir.appendingPathComponent(String(format:"%02d.png",number)),options:.withoutOverwriting)
 return ""
 }
 let root=try fm.url(for:.applicationSupportDirectory,in:.userDomainMask,appropriateFor:nil,create:true).appendingPathComponent("PixelPress/Assets")
 if op=="Asset"{
 guard let id=UUID(uuidString:p) else{throw invalid()}
 return try Data(contentsOf:root.appendingPathComponent(id.uuidString)).base64EncodedString()
 }
 guard let data=Data(base64Encoded:p),let im=NSImage(data:data),let raw=im.tiffRepresentation,let rep=NSBitmapImageRep(data:raw),let png=rep.representation(using:.png,properties:[:]) else{throw invalid()}
 try fm.createDirectory(at:root,withIntermediateDirectories:true)
 let id=UUID().uuidString
 try png.write(to:root.appendingPathComponent(id),options:.atomic)
 return id
 }
 var requests=[String:Handle]()
 func applicationWillTerminate(_ notification:Notification){for h in requests.values{h.cancel()}}
 func applicationShouldTerminateAfterLastWindowClosed(_ sender:NSApplication)->Bool{true}
 func userContentController(_ controller:WKUserContentController,didReceive message:WKScriptMessage,replyHandler reply:@escaping(Any?,String?)->Void){
 guard message.frameInfo.isMainFrame,message.frameInfo.request.url?.standardizedFileURL==Bundle.main.url(forResource:"index",withExtension:"html")?.standardizedFileURL,let m=message.body as? [String:String],let p=m["prompt"],let provider=m["provider"] else {reply(nil,"请求异常");return}
 if ["Asset","StoreImage","Page","Folder","Finish"].contains(provider){
 do{reply(try local(provider,p,m),nil)}catch{reply(nil,error.localizedDescription)};return
 }
 if provider=="Picture" {
 let panel=NSOpenPanel();panel.allowedContentTypes=[.image]
 if panel.runModal() != .OK {reply("",nil);return}
 guard let url=panel.url,let im=NSImage(contentsOf:url),let data=im.tiffRepresentation,let rep=NSBitmapImageRep(data:data),let png=rep.representation(using:.png,properties:[:]) else{reply(nil,"无法解码");return}
 reply(png.base64EncodedString(),nil);return
 }
 if provider=="PNG" {
 let panel=NSSavePanel();panel.nameFieldStringValue="AI科普海报.png"
 do{if panel.runModal() == .OK,let u=panel.url,let data=Data(base64Encoded:p){try data.write(to:u,options:.atomic);reply("已保存",nil)}else{reply("已取消",nil)}}catch{reply(nil,error.localizedDescription)};return
 }
 if provider=="save" {
 let panel=NSSavePanel();panel.nameFieldStringValue="编辑部交付.md"
 do{if panel.runModal() == .OK,let u=panel.url{try p.write(to:u,atomically:true,encoding:.utf8)};reply("",nil)}catch{reply(nil,error.localizedDescription)};return
 }
 let id=m["id"] ?? UUID().uuidString
 if provider=="Cancel"{requests[id]?.cancel();reply("",nil);return}
 let handle=Handle();requests[id]=handle
 DispatchQueue.global().async{
 defer{DispatchQueue.main.async{self.requests.removeValue(forKey:id)}}
 do{
 let result:Any
 if ["store","remove"].contains(provider){result=try credential(provider,p,m["key"] ?? "")}
 else{result=try self.generate(provider,p,m,handle)}
 DispatchQueue.main.async{reply(result,nil)}
 }catch{DispatchQueue.main.async{reply(nil,error.localizedDescription)}}
 }
 }
 func generate(_ provider:String,_ prompt:String,_ m:[String:String],_ handle:Handle)throws->Map{
 func fail(_ text:String)->NSError{NSError(domain:"Studio",code:1,userInfo:[NSLocalizedDescriptionKey:text])}
 if provider=="Codex" || provider=="Research"{
 let dir=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
 try FileManager.default.createDirectory(at:dir,withIntermediateDirectories:true)
 defer{try? FileManager.default.removeItem(at:dir)}
 let t=Process(),out=dir.appendingPathComponent("result"),input=dir.appendingPathComponent("input")
 try prompt.write(to:input,atomically:true,encoding:.utf8)
 let cli=["/Applications/ChatGPT.app/Contents/Resources/codex-cli/CodexCLI.app/Contents/MacOS/codex","/opt/homebrew/bin/codex","/usr/local/bin/codex"].first{FileManager.default.isExecutableFile(atPath:$0)}
 guard let cli else{throw fail("未找到 Codex CLI")}
 t.executableURL=URL(fileURLWithPath:cli);t.currentDirectoryURL=dir
 t.arguments=(provider=="Research" ? ["--search"] : []) + ["exec","--json","--ephemeral","--skip-git-repo-check","--sandbox","read-only","-o",out.path,"-"]
 t.standardInput=try FileHandle(forReadingFrom:input);let events=dir.appendingPathComponent("events")
 FileManager.default.createFile(atPath:events.path,contents:nil)
 let log=try FileHandle(forWritingTo:events)
 t.standardOutput=log;t.standardError=FileHandle.nullDevice
 try handle.begin({if t.isRunning{t.terminate()}}){try t.run()}
 DispatchQueue.global().asyncAfter(deadline:.now()+360){handle.cancel()}
 t.waitUntilExit()
 guard t.terminationStatus==0 else{throw fail("Codex 执行失败，请检查登录状态、额度或网络后重试")}
 try log.close()
 var total=0
 for line in (try? String(contentsOf:events,encoding:.utf8))?.split(separator:"\n") ?? [] {
 if let e=try? JSONSerialization.jsonObject(with:Data(line.utf8)) as? Map,e["type"] as? String=="turn.completed",let u=e["usage"] as? Map {
 total += (u["input_tokens"] as? Int ?? 0)+(u["output_tokens"] as? Int ?? 0)
 }
 }
 return ["text":try String(contentsOf:out,encoding:.utf8),"tokens":total]
 }
 guard ["DeepSeek","Gemini","Draw"].contains(provider) else{throw fail("未知服务")}
 let g=provider != "DeepSeek",model=m["model"] ?? "",typed=m["key"] ?? ""
 let key=typed.isEmpty ? try credential("read",g ? "Gemini":provider,"") : typed
 guard !key.isEmpty else{throw fail("请在模型设置填写 "+provider+" 密钥")}
 guard model.range(of:"^[a-zA-Z0-9._-]+$",options:.regularExpression) != nil else{throw fail("请检查模型 ID")}
 var r=URLRequest(url:URL(string:g ? "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent":"https://api.deepseek.com/chat/completions")!,timeoutInterval:180)
 r.httpMethod="POST";r.setValue("application/json",forHTTPHeaderField:"Content-Type")
 r.setValue(g ? key:"Bearer "+key,forHTTPHeaderField:g ? "x-goog-api-key":"Authorization")
 var body:Map=g ? ["contents":[["parts":[["text":prompt]]]]] : ["model":model,"messages":[["role":"user","content":prompt]]]
 if provider=="Draw"{body["generationConfig"]=["responseModalities":["TEXT","IMAGE"],"imageConfig":["aspectRatio":m["aspect"] ?? "3:4"]] as Map}
 r.httpBody=try JSONSerialization.data(withJSONObject:body)
 let sem=DispatchSemaphore(value:0)
 class Box:@unchecked Sendable{var data:Data?;var status=0}
 let box=Box()
 let task=URLSession.shared.dataTask(with:r){d,res,_ in box.data=d;box.status=(res as? HTTPURLResponse)?.statusCode ?? 0;sem.signal()}
 try handle.begin({task.cancel()}){task.resume()}
 sem.wait()
 guard box.status==200,let d=box.data,let j=try JSONSerialization.jsonObject(with:d) as? Map else{throw fail("\(provider) 请求失败 (\(box.status))，请检查网络、密钥、模型和额度")}
 let item=(j[g ? "candidates":"choices"] as? [Map])?.first
 let content=item?[g ? "content":"message"] as? Map
 if provider=="Draw"{
 for part in content?["parts"] as? [Map] ?? []{
 if let blob=(part["inlineData"] ?? part["inline_data"]) as? Map,let data=blob["data"] as? String{return ["text":data,"tokens":(j["usageMetadata"] as? Map)?["totalTokenCount"] as? Int ?? 0]}
 }
 throw fail("未收到图像，请检查绘图模型、提示词和额度")
 }
 guard let text=g ? (content?["parts"] as? [Map])?.compactMap({$0["text"] as? String}).joined() : content?["content"] as? String else{throw fail("模型未返回文本")}
 let usage=j[g ? "usageMetadata":"usage"] as? Map
 return ["text":text,"tokens":usage?[g ? "totalTokenCount":"total_tokens"] as? Int ?? 0]
 }
}
let app=NSApplication.shared,delegate=Studio()
app.delegate=delegate;app.setActivationPolicy(.regular)
let bar=NSMenu()
for (name,actions) in [("工作室",[("退出","terminate:","q")]),("编辑",[("撤销","undo:","z"),("剪切","cut:","x"),("复制","copy:","c"),("粘贴","paste:","v"),("全选","selectAll:","a")])]{
 let menu=NSMenu(title:name);bar.addItem(withTitle:name,action:nil,keyEquivalent:"").submenu=menu
 for (title,sel,key) in actions{menu.addItem(withTitle:title,action:NSSelectorFromString(sel),keyEquivalent:key)}
}
app.mainMenu=bar
let config=WKWebViewConfiguration()
config.userContentController.addScriptMessageHandler(delegate,contentWorld:.page,name:"studio")
let w=NSWindow(contentRect:NSMakeRect(0,0,1150,760),styleMask:[.titled,.closable,.miniaturizable,.resizable],backing:.buffered,defer:false)
let web=WKWebView(frame:w.contentView!.bounds,configuration:config)
w.title="像素编辑部";w.contentView=web;w.minSize=NSSize(width:940,height:650)
let url=Bundle.main.url(forResource:"index",withExtension:"html")!
web.loadFileURL(url,allowingReadAccessTo:url)
w.center();w.makeKeyAndOrderFront(nil);app.activate(ignoringOtherApps:true);app.run()
