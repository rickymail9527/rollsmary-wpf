using RollsMary.SMS.SMSOperateDbService;
using System.Threading.Tasks;

namespace RollsMary.SMS.Service {
    public interface ISMSOperateDbRepository {


        SetTransferSMSRp SetTransferSMS(SetTransferSMSRt pRt, bool pIsResend = false, bool pIsSMSPreview = false);

        Task<string> SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt);
    }
}
