using StartUpRollsClient.UpdateClientService;
using System.Threading.Tasks;

namespace UpdateRollsClient.Service {

    public interface IUpdateClientRepository {

        Task<CheckUpdateAppFileRp> CheckUpdateAppFileAsync(CheckUpdateAppFileRt pRt, string pEndPoint);


        CheckUpdateAppFileRp CheckUpdateAppFile(CheckUpdateAppFileRt pRt, string pEndPoint);

        string GetEndPointByCageCodeIn(string pCageCodeIn);
    }
}