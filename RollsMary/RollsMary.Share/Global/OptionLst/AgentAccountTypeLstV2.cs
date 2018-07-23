using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentAccountTypeLstV2 {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __Colorlst = new List<Option>();

        static AgentAccountTypeLstV2() {
            __lst.Add(new Option() { Key = "1", Title = Lang.global_txtAgentAccountType1, Icon = "/RollsMary.Share;Component/Resources/images/Card_1-gradient_s.png" });
            __lst.Add(new Option() { Key = "2", Title = Lang.global_txtAgentAccountType2, Icon = "/RollsMary.Share;Component/Resources/images/Card_2-gradient_s.png" });
            __lst.Add(new Option() { Key = "3", Title = Lang.global_txtAgentAccountType3, Icon = "/RollsMary.Share;Component/Resources/images/Card_3-gradient_s.png" });
            __lst.Add(new Option() { Key = "4", Title = Lang.global_txtAgentAccountType4, Icon = "/RollsMary.Share;Component/Resources/images/Card_4-gradient_s.png" });
            __lst.Add(new Option() { Key = "5", Title = Lang.global_txtAgentAccountType5, Icon = "/RollsMary.Share;Component/Resources/images/Card_5-gradient_s.png" });
            __lst.Add(new Option() { Key = "6", Title = Lang.global_txtAgentAccountType6, Icon = "/RollsMary.Share;Component/Resources/images/Card_6-gradient_s.png" });
            __lst.Add(new Option() { Key = "7", Title = Lang.global_txtAgentAccountType7, Icon = "/RollsMary.Share;Component/Resources/images/Card_7-gradient_s.png" });

            __Colorlst.Add(new Option() { Key = "1", Title = "#8D8E90" });
            __Colorlst.Add(new Option() { Key = "2", Title = "#B69D46" });
            __Colorlst.Add(new Option() { Key = "3", Title = "#815691" });
            __Colorlst.Add(new Option() { Key = "4", Title = "#83524C" });
            __Colorlst.Add(new Option() { Key = "5", Title = "#745B3B" });
            __Colorlst.Add(new Option() { Key = "6", Title = "#D8A758" });
            __Colorlst.Add(new Option() { Key = "7", Title = "#E0D6BE" });
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> Options_Color { get { return __Colorlst; } }

    }
}