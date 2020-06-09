using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace CRM.Share.Global.OptionLst {

    public class PromotionSMSAgentTabButtonLst {
        static PromotionSMSAgentTabButtonLst() {
            Options = new DataList<Option> { };
            Options.Add(new Option { Key = "wAgentCode_Display", Title = "{" + Lang.txtAgentCode_Display + "}" });
            Options.Add(new Option { Key = "wTitle_wSex", Title = "{" + Lang.wTitle_wSex + "}" });
            Options.Add(new Option { Key = "wCName", Title = "{" + Lang.txtChinsesName + "}" });
            Options.Add(new Option { Key = "wNickName", Title = "{" + Lang.txtNickName + "}" });
            Options.Add(new Option { Key = "wSMSTel", Title = "{" + Lang.wPhone + "}" });
            Options.Add(new Option { Key = "wRolling", Title = "{" + Lang.txtRolling + "}" });
        }

        public static DataList<Option> Options { get; }
    }
}