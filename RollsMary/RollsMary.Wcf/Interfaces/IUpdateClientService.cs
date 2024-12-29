using RollsMary.Data.RequestModels.UpdateClient;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.UpdateClient;
using System;
using System.Collections.Generic;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IService1" in both code and config file together.
    [ServiceContract]
    public interface IUpdateClientService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckUpdateAppFile")]
        CheckUpdateAppFileRp CheckUpdateAppFile(CheckUpdateAppFileRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEndPointByCageCodeIn")]
        string GetEndPointByCageCodeIn(string pCageCodeIn);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/RefreshProcessToken")]
        string RefreshProcessToken(DateTime pStartDay, int ExpireDays = 30);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetProcessToken")]
        GetProcessTokenRp GetProcessToken();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/CheckExpireDays")]
        int CheckExpireDays();

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/ValidateActionInToken")]
        string ValidateToken(string token);
    }
}
