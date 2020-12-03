using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class AgentAccountTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstImage = new List<Option>();
        private static List<Option> _lstAll = new List<Option>();
        private static List<Option> _lstBenefit = new List<Option>();

        private static List<Option> __normallst = new List<Option>();
        private static List<Option> __gamblerslst = new List<Option>();
        private static List<Option> __agentlst = new List<Option>();
        private static List<Option> __sharelst = new List<Option>();

        private static List<Option> __Colorlst = new List<Option>();
        private static List<Option> __CardTypeLst = new List<Option>();
        //2019-05-27 update 會員級別
        private static List<Option> __AccountTypeAll = new List<Option>();

        private static List<Option> __TelExtAgentAll = new List<Option>();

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
            __lstImage.Add(new Option() { Key = "N01", Title = "/RollsMary.Share;Component/Resources/images/Card_N01.jpg" });
            __lstImage.Add(new Option() { Key = "G01", Title = "/RollsMary.Share;Component/Resources/images/Card_G01.jpg" });
            __lstImage.Add(new Option() { Key = "G02", Title = "/RollsMary.Share;Component/Resources/images/Card_G02.jpg" });
            __lstImage.Add(new Option() { Key = "G03", Title = "/RollsMary.Share;Component/Resources/images/Card_G03.jpg" });
            __lstImage.Add(new Option() { Key = "G04", Title = "/RollsMary.Share;Component/Resources/images/Card_G04.jpg" });
            __lstImage.Add(new Option() { Key = "G05", Title = "/RollsMary.Share;Component/Resources/images/Card_G05.jpg" });
            __lstImage.Add(new Option() { Key = "G06", Title = "/RollsMary.Share;Component/Resources/images/Card_G06.jpg" });
            __lstImage.Add(new Option() { Key = "A01", Title = "/RollsMary.Share;Component/Resources/images/Card_A01.jpg" });
            __lstImage.Add(new Option() { Key = "A02", Title = "/RollsMary.Share;Component/Resources/images/Card_A02.jpg" });
            __lstImage.Add(new Option() { Key = "A03", Title = "/RollsMary.Share;Component/Resources/images/Card_A03.jpg" });
            __lstImage.Add(new Option() { Key = "A04", Title = "/RollsMary.Share;Component/Resources/images/Card_A04.jpg" });
            __lstImage.Add(new Option() { Key = "S01", Title = "/RollsMary.Share;Component/Resources/images/Card_S01.jpg" });
            __lstImage.Add(new Option() { Key = "S02", Title = "/RollsMary.Share;Component/Resources/images/Card_S02.jpg" });


            __normallst.Add(new Option() { Key = "N01", Title = Lang.global_txtAgentAccountType_N01, Icon = "/RollsMary.Share;Component/Resources/images/Card_N01.jpg" });

            __gamblerslst.Add(new Option() { Key = "G01", Title = Lang.global_txtAgentAccountType_G01, Icon = "/RollsMary.Share;Component/Resources/images/Card_G01.jpg" });
            __gamblerslst.Add(new Option() { Key = "G02", Title = Lang.global_txtAgentAccountType_G02, Icon = "/RollsMary.Share;Component/Resources/images/Card_G02.jpg" });
            __gamblerslst.Add(new Option() { Key = "G03", Title = Lang.global_txtAgentAccountType_G03, Icon = "/RollsMary.Share;Component/Resources/images/Card_G03.jpg" });
            __gamblerslst.Add(new Option() { Key = "G04", Title = Lang.global_txtAgentAccountType_G04, Icon = "/RollsMary.Share;Component/Resources/images/Card_G04.jpg" });
            __gamblerslst.Add(new Option() { Key = "G05", Title = Lang.global_txtAgentAccountType_G05, Icon = "/RollsMary.Share;Component/Resources/images/Card_G05.jpg" });
            __gamblerslst.Add(new Option() { Key = "G06", Title = Lang.global_txtAgentAccountType_G06, Icon = "/RollsMary.Share;Component/Resources/images/Card_G06.jpg" });

            __agentlst.Add(new Option() { Key = "A01", Title = Lang.global_txtAgentAccountType_A01, Icon = "/RollsMary.Share;Component/Resources/images/Card_A01.jpg" });
            __agentlst.Add(new Option() { Key = "A02", Title = Lang.global_txtAgentAccountType_A02, Icon = "/RollsMary.Share;Component/Resources/images/Card_A02.jpg" });
            __agentlst.Add(new Option() { Key = "A03", Title = Lang.global_txtAgentAccountType_A03, Icon = "/RollsMary.Share;Component/Resources/images/Card_A03.jpg" });
            __agentlst.Add(new Option() { Key = "A04", Title = Lang.global_txtAgentAccountType_A04, Icon = "/RollsMary.Share;Component/Resources/images/Card_A04.jpg" });

            __sharelst.Add(new Option() { Key = "S01", Title = Lang.global_txtAgentAccountType_S01, Icon = "/RollsMary.Share;Component/Resources/images/Card_S01.jpg" });
            __sharelst.Add(new Option() { Key = "S02", Title = Lang.global_txtAgentAccountType_S02, Icon = "/RollsMary.Share;Component/Resources/images/Card_S02.jpg" });

            __Colorlst.Add(new Option() { Key = "1", Title = "#8D8E90", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FFFFFF")) });
            __Colorlst.Add(new Option() { Key = "2", Title = "#B69D46", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FFFFFF")) });
            __Colorlst.Add(new Option() { Key = "3", Title = "#815691", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FFFFFF")) });
            __Colorlst.Add(new Option() { Key = "4", Title = "#83524C", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FFFFFF")) });
            __Colorlst.Add(new Option() { Key = "5", Title = "#745B3B", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FFFFFF")) });
            __Colorlst.Add(new Option() { Key = "6", Title = "#D8A758", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FFFFFF")) });
            __Colorlst.Add(new Option() { Key = "7", Title = "#E0D6BE", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FFFFFF")) });

            __Colorlst.Add(new Option() { Key = "S01", Title = "#004BA5", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FFFFFF")) });
            __Colorlst.Add(new Option() { Key = "S02", Title = "#000000", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FFFFFF")) });

            __Colorlst.Add(new Option() { Key = "A01", Title = "#FF0000", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __Colorlst.Add(new Option() { Key = "A02", Title = "#FFC500", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __Colorlst.Add(new Option() { Key = "A03", Title = "#B2B2B2", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __Colorlst.Add(new Option() { Key = "A04", Title = "#000000", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FFFFFF")) });

            __Colorlst.Add(new Option() { Key = "N01", Title = "#C2DEFF", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });

            __Colorlst.Add(new Option() { Key = "G01", Title = "#A84BFF", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __Colorlst.Add(new Option() { Key = "G02", Title = "#FFE798", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __Colorlst.Add(new Option() { Key = "G03", Title = "#FFC500", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __Colorlst.Add(new Option() { Key = "G04", Title = "#EEEEEE", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __Colorlst.Add(new Option() { Key = "G05", Title = "#B2B2B2", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#000000")) });
            __Colorlst.Add(new Option() { Key = "G06", Title = "#000000", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#FFFFFF")) });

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

            __TelExtAgentAll.Add(new Option() { Key = "S02", Title = Lang.global_txtAgentAccountType_S02, Color = new SolidColorBrush(Colors.Red) });
            __TelExtAgentAll.Add(new Option() { Key = "G06", Title = Lang.global_txtAgentAccountType_G06, Color = new SolidColorBrush(Colors.Red) });
            __TelExtAgentAll.Add(new Option() { Key = "A04", Title = Lang.global_txtAgentAccountType_A04, Color = new SolidColorBrush(Colors.Red) });
            __TelExtAgentAll.Add(new Option() { Key = "S01", Title = Lang.global_txtAgentAccountType_S01, Color = new SolidColorBrush(Colors.Black) });
            __TelExtAgentAll.Add(new Option() { Key = "G05", Title = Lang.global_txtAgentAccountType_G05, Color = new SolidColorBrush(Colors.Black) });
            __TelExtAgentAll.Add(new Option() { Key = "A03", Title = Lang.global_txtAgentAccountType_A03, Color = new SolidColorBrush(Colors.Black) });
            __TelExtAgentAll.Add(new Option() { Key = "G04", Title = Lang.global_txtAgentAccountType_G04, Color = new SolidColorBrush(Colors.Black) });
            __TelExtAgentAll.Add(new Option() { Key = "G03", Title = Lang.global_txtAgentAccountType_G03, Color = new SolidColorBrush(Colors.Black) });
            __TelExtAgentAll.Add(new Option() { Key = "G02", Title = Lang.global_txtAgentAccountType_G02, Color = new SolidColorBrush(Colors.Black) });
            __TelExtAgentAll.Add(new Option() { Key = "A02", Title = Lang.global_txtAgentAccountType_A02, Color = new SolidColorBrush(Colors.Black) });
            __TelExtAgentAll.Add(new Option() { Key = "G01", Title = Lang.global_txtAgentAccountType_G01, Color = new SolidColorBrush(Colors.Black) });
            __TelExtAgentAll.Add(new Option() { Key = "A01", Title = Lang.global_txtAgentAccountType_A01, Color = new SolidColorBrush(Colors.Black) });
            __TelExtAgentAll.Add(new Option() { Key = "N01", Title = Lang.global_txtAgentAccountType_N01, Color = new SolidColorBrush(Colors.Black) });

            _lstAll.AddRange(__lst);
            _lstAll.AddRange(__normallst);
            _lstAll.AddRange(__gamblerslst);
            _lstAll.AddRange(__agentlst);
            _lstAll.AddRange(__sharelst);
            _lstAll.ForEach(f => _lstBenefit.Add(new Option { Key = f.Key, Title = f.Title.Replace("-", " | "), Color = f.Color }));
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

        public static List<Option> Options_Benefit {
            get {
                return _lstBenefit;
            }
        }
        //2019-05-27 update 會員級別
        public static List<Option> Options_AccountTypeAll { get { return __AccountTypeAll; } }
        public static List<Option> Options__TelExtAgentAll { get { return __TelExtAgentAll; } }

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