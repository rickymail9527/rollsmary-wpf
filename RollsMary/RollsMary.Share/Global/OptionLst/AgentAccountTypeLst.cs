using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentAccountTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstImage = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();

        private static List<Option> __normallst = new List<Option>();
        private static List<Option> __gamblerslst = new List<Option>();
        private static List<Option> __agentlst = new List<Option>();
        private static List<Option> __sharelst = new List<Option>();

        private static List<Option> __Colorlst = new List<Option>();
        private static List<Option> __CardTypeLst = new List<Option>();
        //2019-05-27 update 會員級別
        private static List<Option> __AccountTypeAll = new List<Option>();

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

            // OP#25342 尊華會
            __lstImage.Add(new Option() { Key = "N01", Title = "/RollsMary.Share;Component/Resources/images/Card_N.png" });
            __lstImage.Add(new Option() { Key = "G01", Title = "/RollsMary.Share;Component/Resources/images/Card_G.png" });
            __lstImage.Add(new Option() { Key = "G02", Title = "/RollsMary.Share;Component/Resources/images/Card_G.png" });
            __lstImage.Add(new Option() { Key = "G03", Title = "/RollsMary.Share;Component/Resources/images/Card_G.png" });
            __lstImage.Add(new Option() { Key = "G04", Title = "/RollsMary.Share;Component/Resources/images/Card_G.png" });
            __lstImage.Add(new Option() { Key = "G05", Title = "/RollsMary.Share;Component/Resources/images/Card_G.png" });
            __lstImage.Add(new Option() { Key = "G06", Title = "/RollsMary.Share;Component/Resources/images/Card_G.png" });
            __lstImage.Add(new Option() { Key = "A01", Title = "/RollsMary.Share;Component/Resources/images/Card_A.png" });
            __lstImage.Add(new Option() { Key = "A02", Title = "/RollsMary.Share;Component/Resources/images/Card_A.png" });
            __lstImage.Add(new Option() { Key = "A03", Title = "/RollsMary.Share;Component/Resources/images/Card_A.png" });
            __lstImage.Add(new Option() { Key = "A04", Title = "/RollsMary.Share;Component/Resources/images/Card_A.png" });
            __lstImage.Add(new Option() { Key = "S01", Title = "/RollsMary.Share;Component/Resources/images/Card_S.png" });
            __lstImage.Add(new Option() { Key = "S02", Title = "/RollsMary.Share;Component/Resources/images/Card_S.png" });


            __normallst.Add(new Option() { Key = "N01", Title = Lang.global_txtAgentAccountType_N01, Icon = "/RollsMary.Share;Component/Resources/images/Card_N.png" });

            __gamblerslst.Add(new Option() { Key = "G01", Title = Lang.global_txtAgentAccountType_G01, Icon = "/RollsMary.Share;Component/Resources/images/Card_G.png" });
            __gamblerslst.Add(new Option() { Key = "G02", Title = Lang.global_txtAgentAccountType_G02, Icon = "/RollsMary.Share;Component/Resources/images/Card_G.png" });
            __gamblerslst.Add(new Option() { Key = "G03", Title = Lang.global_txtAgentAccountType_G03, Icon = "/RollsMary.Share;Component/Resources/images/Card_G.png" });
            __gamblerslst.Add(new Option() { Key = "G04", Title = Lang.global_txtAgentAccountType_G04, Icon = "/RollsMary.Share;Component/Resources/images/Card_G.png" });
            __gamblerslst.Add(new Option() { Key = "G05", Title = Lang.global_txtAgentAccountType_G05, Icon = "/RollsMary.Share;Component/Resources/images/Card_G.png" });
            __gamblerslst.Add(new Option() { Key = "G06", Title = Lang.global_txtAgentAccountType_G06, Icon = "/RollsMary.Share;Component/Resources/images/Card_G.png" });

            __agentlst.Add(new Option() { Key = "A01", Title = Lang.global_txtAgentAccountType_A01, Icon = "/RollsMary.Share;Component/Resources/images/Card_A.png" });
            __agentlst.Add(new Option() { Key = "A02", Title = Lang.global_txtAgentAccountType_A02, Icon = "/RollsMary.Share;Component/Resources/images/Card_A.png" });
            __agentlst.Add(new Option() { Key = "A03", Title = Lang.global_txtAgentAccountType_A03, Icon = "/RollsMary.Share;Component/Resources/images/Card_A.png" });
            __agentlst.Add(new Option() { Key = "A04", Title = Lang.global_txtAgentAccountType_A04, Icon = "/RollsMary.Share;Component/Resources/images/Card_A.png" });

            __sharelst.Add(new Option() { Key = "S01", Title = Lang.global_txtAgentAccountType_S01, Icon = "/RollsMary.Share;Component/Resources/images/Card_S.png" });
            __sharelst.Add(new Option() { Key = "S02", Title = Lang.global_txtAgentAccountType_S02, Icon = "/RollsMary.Share;Component/Resources/images/Card_S.png" });

            __Colorlst.Add(new Option() { Key = "1", Title = "#8D8E90" });
            __Colorlst.Add(new Option() { Key = "2", Title = "#B69D46" });
            __Colorlst.Add(new Option() { Key = "3", Title = "#815691" });
            __Colorlst.Add(new Option() { Key = "4", Title = "#83524C" });
            __Colorlst.Add(new Option() { Key = "5", Title = "#745B3B" });
            __Colorlst.Add(new Option() { Key = "6", Title = "#D8A758" });
            __Colorlst.Add(new Option() { Key = "7", Title = "#E0D6BE" });

            __Colorlst.Add(new Option() { Key = "S01", Title = "#9D492E" });
            __Colorlst.Add(new Option() { Key = "S02", Title = "#A99563" });

            __Colorlst.Add(new Option() { Key = "A01", Title = "#E5B857" });
            __Colorlst.Add(new Option() { Key = "A02", Title = "#E5B857" });
            __Colorlst.Add(new Option() { Key = "A03", Title = "#39D1DB" });
            __Colorlst.Add(new Option() { Key = "A04", Title = "#D55C5C" });

            __Colorlst.Add(new Option() { Key = "N01", Title = "#C3CCD4" });

            __Colorlst.Add(new Option() { Key = "G01", Title = "#8D2CE3" });
            __Colorlst.Add(new Option() { Key = "G02", Title = "#8D2CE3" });
            __Colorlst.Add(new Option() { Key = "G03", Title = "#8D2CE3" });
            __Colorlst.Add(new Option() { Key = "G04", Title = "#8D2CE3" });
            __Colorlst.Add(new Option() { Key = "G05", Title = "#F460B5" });
            __Colorlst.Add(new Option() { Key = "G06", Title = "#55B85D" });

            __CardTypeLst.Add(new Option() { Key = "S01", Title = Lang.global_txtAgentAccountType_S });
            __CardTypeLst.Add(new Option() { Key = "S02", Title = Lang.global_txtAgentAccountType_S });
            __CardTypeLst.Add(new Option() { Key = "A01", Title = Lang.global_txtAgentAccountType_A });
            __CardTypeLst.Add(new Option() { Key = "A02", Title = Lang.global_txtAgentAccountType_A });
            __CardTypeLst.Add(new Option() { Key = "A03", Title = Lang.global_txtAgentAccountType_A });
            __CardTypeLst.Add(new Option() { Key = "A04", Title = Lang.global_txtAgentAccountType_A });
            __CardTypeLst.Add(new Option() { Key = "N01", Title = Lang.global_txtAgentAccountType_N });
            __CardTypeLst.Add(new Option() { Key = "G01", Title = Lang.global_txtAgentAccountType_G });
            __CardTypeLst.Add(new Option() { Key = "G02", Title = Lang.global_txtAgentAccountType_G });
            __CardTypeLst.Add(new Option() { Key = "G03", Title = Lang.global_txtAgentAccountType_G });
            __CardTypeLst.Add(new Option() { Key = "G04", Title = Lang.global_txtAgentAccountType_G });
            __CardTypeLst.Add(new Option() { Key = "G05", Title = Lang.global_txtAgentAccountType_G });
            __CardTypeLst.Add(new Option() { Key = "G06", Title = Lang.global_txtAgentAccountType_G });

            _lstAll.AddRange(__lst);
            _lstAll.AddRange(__normallst);
            _lstAll.AddRange(__gamblerslst);
            _lstAll.AddRange(__agentlst);
            _lstAll.AddRange(__sharelst);
            //2019-05-27 update 會員級別
            __AccountTypeAll.AddRange(__normallst);
            __AccountTypeAll.AddRange(__gamblerslst);
            __AccountTypeAll.AddRange(__agentlst);
            __AccountTypeAll.AddRange(__sharelst);

        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> ImageOptions { get { return __lstImage; } }

        public static List<Option> NormalOptions { get { return __normallst; } }

        public static List<Option> GamblersOptions { get { return __gamblerslst; } }

        public static List<Option> AgentOptions { get { return __agentlst; } }

        public static List<Option> ShareOptions { get { return __sharelst; } }

        public static List<Option> Options_Color { get { return __Colorlst; } }

        public static List<Option> Options_CardType { get { return __CardTypeLst; } }

        public static List<Option> Options_All {
            get {
                return _lstAll;
            }
        }
        //2019-05-27 update 會員級別
        public static List<Option> Options_AccountTypeAll { get { return __AccountTypeAll; } }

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