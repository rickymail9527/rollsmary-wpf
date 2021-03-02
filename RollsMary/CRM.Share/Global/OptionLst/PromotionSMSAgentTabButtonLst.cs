using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace CRM.Share.Global.OptionLst {

    public class PromotionSMSAgentTabButtonLst {
        private static DataList<Option> __lst = new DataList<Option>();

        static PromotionSMSAgentTabButtonLst() {
            __lst.Add(new Option { Key = "wAgentCode_Display", Title = "{" + Lang.txtAgentCode_Display + "}" });
            __lst.Add(new Option { Key = "wTitle_wSex", Title = "{" + Lang.wTitle_wSex + "}" });
            __lst.Add(new Option { Key = "wCName", Title = "{" + Lang.txtChinsesName + "}" });
            __lst.Add(new Option { Key = "wNickName", Title = "{" + Lang.txtNickName + "}" });
            __lst.Add(new Option { Key = "wSMSTel", Title = "{" + Lang.wPhone + "}" });
            __lst.Add(new Option { Key = "wRolling", Title = "{" + Lang.txtRolling + "}" });
        }

        public static DataList<Option> Options { get { return __lst; } }
    }
}