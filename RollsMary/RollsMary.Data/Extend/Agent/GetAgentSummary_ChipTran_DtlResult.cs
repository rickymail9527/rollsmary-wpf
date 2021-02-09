
using RollsMary.Share.Resources;
using System.Runtime.Serialization;
using System.Linq;

namespace RollsMary.Data.DataContext.AgentContext {
    public partial class GetAgentSummary_ChipTran_DtlResult {
        private string _wChipStoreType;


        [DataMember]
        public string wChipStoreType {
            get {
                if (new string[] { "WIN", "WIN_C", "WIN_N", "WIN_C_N" }.Contains(wStoreType))
                    _wChipStoreType = Lang.txtBChipWin;
                else
                    _wChipStoreType = Lang.txtBChipStore;
                return _wChipStoreType;

            }
            set { _wChipStoreType = value; }
        }

    }
}

