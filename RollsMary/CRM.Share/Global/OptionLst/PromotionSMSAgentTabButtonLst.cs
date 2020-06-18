using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace CRM.Share.Global.OptionLst {
    public class PromotionSMSAgentTabButtonLst {
        private static DataList<Option> __options;
        public static DataList<Option> Options {
            get {
                if (__options == null) {
                    __options = new DataList<Option> {
                        new Option { Key = "wAgentCode_Display", Title = "{" + Lang.txtAgentCode_Display + "}" },
                        new Option { Key = "wTitle_wSex", Title = "{" + Lang.wTitle_wSex + "}" },
                        new Option { Key = "wCName", Title = "{" + Lang.txtChinsesName + "}" },
                        new Option { Key = "wNickName", Title = "{" + Lang.txtNickName + "}" },
                        new Option { Key = "wSMSTel", Title = "{" + Lang.wPhone + "}" },
                        new Option { Key = "wRolling", Title = "{" + Lang.txtRolling + "}" }
                    };
                }

                return __options;
            }
        }
    }
}