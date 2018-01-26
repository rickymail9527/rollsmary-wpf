using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentAccountTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstImage = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();

        private static List<Option> __gamblerslst = new List<Option>();
        private static List<Option> __agentlst = new List<Option>();
        private static List<Option> __sharelst = new List<Option>();

        static AgentAccountTypeLst() {
            __lst.Add(new Option() { Key = "1", Title = Lang.global_txtAgentAccountType1, Icon = "/RollsMary.Share;Component/Resources/images/Card_1-gradient_s.png" });
            __lst.Add(new Option() { Key = "2", Title = Lang.global_txtAgentAccountType2, Icon = "/RollsMary.Share;Component/Resources/images/Card_2-gradient_s.png" });
            __lst.Add(new Option() { Key = "3", Title = Lang.global_txtAgentAccountType3, Icon = "/RollsMary.Share;Component/Resources/images/Card_3-gradient_s.png" });
            __lst.Add(new Option() { Key = "4", Title = Lang.global_txtAgentAccountType4, Icon = "/RollsMary.Share;Component/Resources/images/Card_4-gradient_s.png" });
            __lst.Add(new Option() { Key = "5", Title = Lang.global_txtAgentAccountType5, Icon = "/RollsMary.Share;Component/Resources/images/Card_5-gradient_s.png" });
            __lst.Add(new Option() { Key = "6", Title = Lang.global_txtAgentAccountType6, Icon = "/RollsMary.Share;Component/Resources/images/Card_6-gradient_s.png" });
            __lst.Add(new Option() { Key = "7", Title = Lang.global_txtAgentAccountType7, Icon = "/RollsMary.Share;Component/Resources/images/Card_7-gradient_s.png" });

            __lstImage.Add(new Option() { Key = "1", Title = "/RollsMary.Share;Component/Resources/images/Card_1-gradient_s.png" });
            __lstImage.Add(new Option() { Key = "2", Title = "/RollsMary.Share;Component/Resources/images/Card_2-gradient_s.png" });
            __lstImage.Add(new Option() { Key = "3", Title = "/RollsMary.Share;Component/Resources/images/Card_3-gradient_s.png" });
            __lstImage.Add(new Option() { Key = "4", Title = "/RollsMary.Share;Component/Resources/images/Card_4-gradient_s.png" });
            __lstImage.Add(new Option() { Key = "5", Title = "/RollsMary.Share;Component/Resources/images/Card_5-gradient_s.png" });
            __lstImage.Add(new Option() { Key = "6", Title = "/RollsMary.Share;Component/Resources/images/Card_6-gradient_s.png" });
            __lstImage.Add(new Option() { Key = "7", Title = "/RollsMary.Share;Component/Resources/images/Card_7-gradient_s.png" });
            __lstImage.Add(new Option() { Key = "G01", Title = "/RollsMary.Share;Component/Resources/images/Card_1-gradient_s.png" });
            __lstImage.Add(new Option() { Key = "G02", Title = "/RollsMary.Share;Component/Resources/images/Card_2-gradient_s.png" });
            __lstImage.Add(new Option() { Key = "G03", Title = "/RollsMary.Share;Component/Resources/images/Card_3-gradient_s.png" });
            __lstImage.Add(new Option() { Key = "G04", Title = "/RollsMary.Share;Component/Resources/images/Card_4-gradient_s.png" });
            __lstImage.Add(new Option() { Key = "A01", Title = "/RollsMary.Share;Component/Resources/images/Card_5-gradient_s.png" });
            __lstImage.Add(new Option() { Key = "A02", Title = "/RollsMary.Share;Component/Resources/images/Card_6-gradient_s.png" });
            __lstImage.Add(new Option() { Key = "A03", Title = "/RollsMary.Share;Component/Resources/images/Card_7-gradient_s.png" });
            __lstImage.Add(new Option() { Key = "S01", Title = "/RollsMary.Share;Component/Resources/images/Card_3-gradient_s.png" });
            __lstImage.Add(new Option() { Key = "S02", Title = "/RollsMary.Share;Component/Resources/images/Card_4-gradient_s.png" });


            __gamblerslst.Add(new Option() { Key = "G01", Title = Lang.global_txtAgentAccountType_G01, Icon = "/RollsMary.Share;Component/Resources/images/Card_1-gradient_s.png" });
            __gamblerslst.Add(new Option() { Key = "G02", Title = Lang.global_txtAgentAccountType_G02, Icon = "/RollsMary.Share;Component/Resources/images/Card_2-gradient_s.png" });
            __gamblerslst.Add(new Option() { Key = "G03", Title = Lang.global_txtAgentAccountType_G03, Icon = "/RollsMary.Share;Component/Resources/images/Card_3-gradient_s.png" });
            __gamblerslst.Add(new Option() { Key = "G04", Title = Lang.global_txtAgentAccountType_G04, Icon = "/RollsMary.Share;Component/Resources/images/Card_4-gradient_s.png" });

            __agentlst.Add(new Option() { Key = "A01", Title = Lang.global_txtAgentAccountType_A01, Icon = "/RollsMary.Share;Component/Resources/images/Card_5-gradient_s.png" });
            __agentlst.Add(new Option() { Key = "A02", Title = Lang.global_txtAgentAccountType_A02, Icon = "/RollsMary.Share;Component/Resources/images/Card_6-gradient_s.png" });
            __agentlst.Add(new Option() { Key = "A03", Title = Lang.global_txtAgentAccountType_A03, Icon = "/RollsMary.Share;Component/Resources/images/Card_7-gradient_s.png" });

            __sharelst.Add(new Option() { Key = "S01", Title = Lang.global_txtAgentAccountType_S01, Icon = "/RollsMary.Share;Component/Resources/images/Card_3-gradient_s.png" });
            __sharelst.Add(new Option() { Key = "S02", Title = Lang.global_txtAgentAccountType_S02, Icon = "/RollsMary.Share;Component/Resources/images/Card_4-gradient_s.png" });

            _lstAll.AddRange(__lst);
            _lstAll.AddRange(__gamblerslst);
            _lstAll.AddRange(__agentlst);
            _lstAll.AddRange(__sharelst);
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> ImageOptions { get { return __lstImage; } }

        public static List<Option> GamblersOptions { get { return __gamblerslst; } }

        public static List<Option> AgentOptions { get { return __agentlst; } }

        public static List<Option> ShareOptions { get { return __sharelst; } }

        public static List<Option> Options_All {
            get {
                return _lstAll;
            }
        }

        /*

          <data name="global_txtAgentAccountType1" xml:space="preserve">
            <value>太陽客戶</value>
          </data>
          <data name="global_txtAgentAccountType2" xml:space="preserve">
            <value>金太陽</value>
          </data>
          <data name="global_txtAgentAccountType3" xml:space="preserve">
            <value>卓越</value>
          </data>
          <data name="global_txtAgentAccountType4" xml:space="preserve">
            <value>非凡</value>
          </data>
          <data name="global_txtAgentAccountType5" xml:space="preserve">
            <value>奇蹟</value>
          </data>
          <data name="global_txtAgentAccountType6" xml:space="preserve">
            <value>傳奇</value>
          </data>
          <data name="global_txtAgentAccountType7" xml:space="preserve">
            <value>至尊</value>
          </data>

          <data name="global_txtAgentAccountType1" xml:space="preserve">
            <value>太陽客戶</value>
          </data>
          <data name="global_txtAgentAccountType2" xml:space="preserve">
            <value>金太陽</value>
          </data>
          <data name="global_txtAgentAccountType3" xml:space="preserve">
            <value>非凡</value>
          </data>
          <data name="global_txtAgentAccountType4" xml:space="preserve">
            <value>至尊</value>
          </data>

        */

    }
}