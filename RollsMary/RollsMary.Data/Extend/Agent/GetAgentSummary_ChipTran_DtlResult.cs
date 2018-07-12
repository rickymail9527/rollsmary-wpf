
using RollsMary.Share.Resources;
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.AgentContext {
    public partial class GetAgentSummary_ChipTran_DtlResult {
        private string _wChipStoreType;


        [DataMember]
        public string wChipStoreType {
            get {
                if (wStoreType.Contains("WIN"))
                    _wChipStoreType = Lang.txtBChipWin;
                else
                    _wChipStoreType = Lang.txtBChipStore;
                return _wChipStoreType;

            }
            set { _wChipStoreType = value; }
        }

    }
}

