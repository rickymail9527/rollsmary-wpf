using RollsMary.Ops.Tw.Models.RollexSvc;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Ops.Tw.Models {

    public interface IAgentModel : INotifyPropertyChanged, GalaSoft.MvvmLight.ICleanup {
        Task<GetAgentLstRp> GetAgentLst(AgentRt rt);

        Task<GetAgentByAgentCodeRp> GetAgentByAgentCode(GetAgentByAgentCodeRt rt);

        Task<GetLevelSetRp> GetLevelSet(OnlyBaseRt rt);

        Task<GetCountryLstRp> GetCountryLst(OnlyBaseRt rt);

        Task<GetAgentLangLstRp> GetAgentLangLst(OnlyBaseRt rt);

        Task<CreateAgentRp> CreateAgent(CreateAgentRt rt);

        Task<OnlyMsgRp> UpdateAgent(CreateAgentRt rt);

        Task<OnlyMsgRp> DeleteAgent(CreateAgentRt rt);

        Task<GetAgentExistsRp> GetAgentExists(GetAgentExistsRt rt);

        Task<GetMAgentSameCodeRp> GetMAgentSameCode(GetMAgentSameCodeRt rt);

        Task<GetAgentAnyTranRp> GetAgentAnyTran(GetAgentAnyTranRt rt);

        Task<GetAgentRemarkHisRp> GetAgentRemarkHis(GetAgentRemarkHisRt rt);

        Task<GetMAgentRp> GetMAgent(GetMAgentRt rt);

        Task<GetMAgentRp> GetMAgentByCodeIn(GetMAgentByCodeInRt rt);

        Task<OnlyMsgRp> CreateUpdAgentRemarkHis(CreateUpdAgentRemarkHisRt rt);

        Task<GetOperateAgentCustomerRp> GetOperateAgentCustomerLst(GetOperateAgentCustomerRt rt);
    }
}