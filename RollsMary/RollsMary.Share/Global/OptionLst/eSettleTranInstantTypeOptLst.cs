using RollsMary.Share.OptionItem;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {

    public class eSettleTranInstantTypeOptLst : StatusLst {

        public eSettleTranInstantTypeOptLst() {
            Add("", Lang.All);
            Add("NORMAL", Lang.eSettleTranStatusOpt_C);
            Add("VOID", Lang.txtCancel);
        }
    }
}