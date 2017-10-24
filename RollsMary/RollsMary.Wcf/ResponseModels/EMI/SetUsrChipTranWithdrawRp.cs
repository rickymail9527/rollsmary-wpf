using RollsMary.Data.DataContext.EMIDataContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace RollsMary.Wcf.ResponseModels.EMI {
    public class SetUsrChipTranWithdrawRp : BaseListRp {
        public List<SetUsrChipTranWithdrawResult> wLst { get; set; }
    }
}