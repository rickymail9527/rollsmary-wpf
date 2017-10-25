using RollsMary.Data.RequestModels.SMSOperateDb;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.SMSOperateDb;
using System.ServiceModel;
using System.ServiceModel.Web;


namespace RollsMary.Wcf.Interfaces {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "ISMSOperateDbService" in both code and config file together.
    [ServiceContract]
    public interface ISMSOperateDbService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessSMS")]
        string SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTransferSMS")]
        SetTransferSMSRp SetTransferSMS(SetTransferSMSRt pRt, bool pIsResend = false, bool pIsSMSPreview = false);


    }
}
