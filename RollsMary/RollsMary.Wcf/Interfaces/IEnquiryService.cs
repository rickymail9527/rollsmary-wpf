using RollsMary.Data.RequestModels.Enquiry;
using RollsMary.Wcf.Behaviors;
using RollsMary.Wcf.ResponseModels.Enquiry;
using System.ServiceModel;
using System.ServiceModel.Web;

namespace RollsMary.Wcf.Interfaces {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the interface name "IEnquiryService" in both code and config file together.
    [ServiceContract]
    public interface IEnquiryService {
        //[OperationInspectorBehavior][OperationContract]

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetEnquiryTranLog")]
        GetEnquiryTranLogRp GetEnquiryTranLog(GetEnquiryTranLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSOrBySeqNo")]
        GetSMSRp GetSMS(GetSMSRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSDtl")]
        GetSMSDtlRp GetSMSDtl(GetSMSDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSMSMessageLang")]
        GetSMSMessageLangRp GetSMSMessageLang(GetSMSMessageLangRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollEnq")]
        GetRollEnqRp GetRollEnq(GetRollEnqRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetRollEnq_Grp")]
        GetRollEnq_GrpRp GetRollEnq_Grp(GetRollEnqRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetPotentialAgent")]
        GetPotentialAgentRp GetPotentialAgent(GetPotentialAgentRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SetSMSDtl")]
        GetSMSDtlByIdRp SetSMSDtl(SetSMSDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/SUNERP_SetSMSDtl")]
        GetSMSDtlByIdRp SUNERP_SetSMSDtl(SetSMSDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOEnquiry")]
        GetIOEnquiryRp GetIOEnquiry(GetIOEnquiryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIOEnquiryDtl")]
        GetIOEnquiryDtlRp GetIOEnquiryDtl(GetIOEnquiryDtlRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/WriteUserEnquiryLog")]
        string WriteUserEnquiryLog(RollsMary.Data.RequestModels.WriteUserEnquiryLogRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetSettleItemSetSummary_ByAgentCodeIn")]
        GetSettleItemSetSummary_ByAgentCodeInRp GetSettleItemSetSummary_ByAgentCodeIn(GetSettleItemSetSummary_ByAgentCodeInRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCiscoActionHistory_Enquiry")]
        GetCiscoActionHistory_EnquiryRp GetCiscoActionHistory_Enquiry(GetCiscoActionHistory_EnquiryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetCiscoActionHistoryDtl_Enquiry")]
        GetCiscoActionHistoryDtl_EnquiryRp GetCiscoActionHistoryDtl_Enquiry(GetCiscoActionHistoryDtl_EnquiryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetApiAuthTran")]
        GetApiAuthTranRp GetApiAuthTran(GetApiAuthTranRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetApiAuthTranDtl")]
        GetApiAuthTranDtlRp GetApiAuthTranDtl(GetApiAuthTranRt pRt);
        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetIVRActionVerifyRequestDtl_Enquiry")]
        GetIVRActionVerifyRequestDtl_EnquiryRp GetIVRActionVerifyRequestDtl_Enquiry(GetIVRActionVerifyRequestDtl_EnquiryRt pRt);

        [OperationInspectorBehavior]
        [OperationContract]
        [WebInvoke(Method = "POST", UriTemplate = "/GetTranLogDetail")]
        GetTranLogDetailRp GetTranLogDetail(GetTranLogDetailRt pRt);
    }
}