using RollsMary.Data.RequestModels.SMS;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.SMS;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    [ServiceContract]
    public interface ISMSService {

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSLvl1Template")]
        GetSMSLvl1TemplateRp GetSMSLvl1Template(GetSMSTemplateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSLvl2Template")]
        GetSMSLvl2TemplateRp GetSMSLvl2Template(GetSMSTemplateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSLvl3Template")]
        GetSMSLvl3TemplateRp GetSMSLvl3Template(GetSMSTemplateRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetLastRowDataWithName")]
        GetDataTableRp GetLastRowDataWithName(GetLastRowDataWithNameRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetDataWithStoredProcedure")]
        GetDataTableRp GetDataWithStoredProcedure(GetDataWithStoredProcedureRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetProcessSMS")]
        string SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTransferSMS")]
        SetTransferSMSRp SetTransferSMS(SetTransferSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTransferCentreSMS")]
        SetTransferSMSRp SetTransferSMSCentre(SetTransferSMSCentreRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetMonthlyInterest_MissingSMS")]
        void GetMonthlyInterest_MissingSMS(GetMonthlyInterest_MissingSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetTransferSMSCRM")]
        SetTransferSMSRp SetTransferSMSCRM(SetTransferSMSCRMRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSMSRecovery")]
        string SetSMSRecovery(SetSMSRecoveryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetOneTimePassword")]
        string SetOneTimePassword(SetOneTimePWRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetManualPendingSMSList")]
        GetManualPendingSMSListRp GetManualPendingSMSList(GetManualPendingSMSListRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSQueProcsByRowID")]
        GetSMSQueProcsByRowIDRp GetSMSQueProcsByRowID(GetSMSQueProcsByRowIDRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSUNERPSMSQueProcs")]
        SetSUNERPSMSQueProcsRp SetSUNERPSMSQueProcs(SetSUNERPSMSQueProcsRt pRt);
    }
}