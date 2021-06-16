using RollsMary.Ops.Tw.Models.RollexSvc;
using RollsMary.Ops.Tw.Wcf;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Ops.Tw.Models {
    public interface IUtilModel : INotifyPropertyChanged, GalaSoft.MvvmLight.ICleanup {
        Task<CheckProcessRp> CheckBeforeProcess(CheckBeforeProcessRt rt);

        Task<GetLookUpLstRp> GetLookUpLst(GetLookUpLstRt rt);

        Task<CheckProcessRp> CheckBeforeProcess(string fromName, string pUserActionCode, AcsPageAction pageAction
            , string pEntry = "", string pRecKey = "", string pAuthFunction = "");

        Task<GenAccessTokenRp> GenAccessToken(string pParam);

        Task<OnlyMsgRp> WriteErrorLog(WriteErrorLogRt rt);
    }
}
