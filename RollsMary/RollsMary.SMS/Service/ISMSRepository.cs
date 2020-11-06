using RollsMary.SMS.SMSService;
using System.Threading.Tasks;

namespace RollsMary.SMS.Service {

    public interface ISMSRepository {
        GetDataTableRp GetLastRowDataWithName(string pName);

        GetDataTableRp GetDataWithStoredProcedure(string pStoreProcedureName, long pRowID);

        SetTransferSMSRp SetTransferSMS(SetTransferSMSRt pRt);

        SetTransferSMSRp SetTransferSMSCentre(SetTransferSMSCentreRt pRt);

        Task<string> SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt);

        void GetMonthlyInterest_MissingSMS(GetMonthlyInterest_MissingSMSRt pRt);

        SetTransferSMSRp SetTransferSMSCRM(SetTransferSMSCRMRt pRt);

        Task<string> SetSMSRecovery(SetSMSRecoveryRt pRt);

        Task<string> SetOneTimePassword(SetOneTimePWRt pRt);

        Task<SendBaseSunERPSMSResultRp> SendBaseSunERPSMSResultAsync(SendBaseSunERPSMSResultRt pRt);
    }
}