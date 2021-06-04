using RollsMary.Enquiry.EnquiryService;
using System.Threading.Tasks;


namespace RollsMary.Enquiry.Service {
    public interface IEnquiryRepository {
        Task<GetEnquiryTranLogRp> GetEnquiryTranLog(GetEnquiryTranLogRt pRt);

        Task<GetSMSRp> GetSMS(GetSMSRt pRt);

        Task<GetSMSDtlRp> GetSMSDtl(GetSMSDtlRt pRt);

        Task<GetSMSMessageLangRp> GetSMSMessageLang(GetSMSMessageLangRt pRt);

        Task<GetRollEnq_GrpRp> GetRollEnq_Grp(GetRollEnqRt pRt);

        Task<GetRollEnqRp> GetRollEnq(GetRollEnqRt pRt);

        Task<GetPotentialAgentRp> GetPotentialAgent(GetPotentialAgentRt pRt);

        Task<GetSMSDtlByIdRp> SetSMSDtl(SetSMSDtlRt pRt);
        Task<GetSMSDtlByIdRp> SUNERP_SetSMSDtl(SetSMSDtlRt pRt);

        Task<GetIOEnquiryRp> GetIOEnquiry(GetIOEnquiryRt pRt);

        Task<GetIOEnquiryDtlRp> GetIOEnquiryDtl(GetIOEnquiryDtlRt pRt);

        Task<string> WriteUserEnquiryLog(WriteUserEnquiryLogRt pRt);

        Task<GetSettleItemSetSummary_ByAgentCodeInRp> GetSettleItemSetSummary_ByAgentCodeIn(GetSettleItemSetSummary_ByAgentCodeInRt pRt);

        Task<GetCiscoActionHistory_EnquiryRp> GetCiscoActionHistory_EnquiryAsync(GetCiscoActionHistory_EnquiryRt pRt);
        Task<GetCiscoActionHistoryDtl_EnquiryRp> GetCiscoActionHistoryDtl_EnquiryAsync(GetCiscoActionHistoryDtl_EnquiryRt pRt);

        Task<GetApiAuthTranRp> GetApiAuthTranAsync(GetApiAuthTranRt pRt);

        Task<GetApiAuthTranDtlRp> GetApiAuthTranDtlAsync(GetApiAuthTranRt pRt);
        Task<GetIVRActionVerifyRequestDtl_EnquiryRp> GetIVRActionVerifyRequestDtl_EnquiryAsync(GetIVRActionVerifyRequestDtl_EnquiryRt pRt);

        Task<GetTranLogDetailRp> GetTranLogDetail(GetTranLogDetailRt pRt);
    }
}
