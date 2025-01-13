### Message Inspector
- [訊息偵測器](https://learn.microsoft.com/zh-tw/dotnet/framework/wcf/samples/message-inspectors)
### Web.config
#### system.serviceModel 區塊
增加下方區塊, 請注意 **name** 的值要相同
```xml
<extensions>
    <behaviorExtensions>
        <add name="messageInspector" type="RollsMary.Wcf.Behaviors.MessageInspectorExtensionElement, RollsMary.Wcf" />
    </behaviorExtensions>
</extensions>
```
```xml
<behaviors>
   <endpointBehaviors>
     <behavior name="messageInspector">
        <messageInspector />
     </behavior>
   </endpointBehaviors>
</behaviors>
```
#### 目前監控區塊
需要增加 behaviorConfiguration 屬性
```xml
<service name="RollsMary.Wcf.Services.AgentService">
    <endpoint binding="customBinding" bindingConfiguration="customBindingGZip" contract="RollsMary.Wcf.Interfaces.IAgentService" behaviorConfiguration="messageInspector" />
</service>
<service name="RollsMary.Wcf.Services.BaseService">
    <endpoint binding="customBinding" bindingConfiguration="customBindingGZip" contract="RollsMary.Wcf.Interfaces.IBaseService" behaviorConfiguration="messageInspector" />
</service>
```