using CRM.IM.IMService;

namespace CRM.IM.Service {
    public interface IIMRepository {

        GetUserLstForIM_Rp GetUserLstForIM(GetUserLstForIM_Rt pRt);
    }
}
