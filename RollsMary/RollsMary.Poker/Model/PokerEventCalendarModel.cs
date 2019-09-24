using Microstar.Navigator.MvvmSharp;
using System.Windows;

namespace RollsMary.Poker.Model {
    public class PokerEventCalendarModel : MvvmObserver {

        private int? __TotalPlayer_1;
        public int? TotalPlayer_1 {
            get { return __TotalPlayer_1; }
            set { this.SetValue(ref __TotalPlayer_1, value); }
        }

        private int? __TotalHidePokerTran;
        public int? TotalHidePokerTran {
            get { return __TotalHidePokerTran; }
            set { this.SetValue(ref __TotalHidePokerTran, value); }
        }

        private string __PlayerRecStage_1;
        public string PlayerRecStage_1 {
            get { return __PlayerRecStage_1; }
            set { this.SetValue(ref __PlayerRecStage_1, value); }
        }

        private int? __TotalPlayer_2;
        public int? TotalPlayer_2 {
            get { return __TotalPlayer_2; }
            set { this.SetValue(ref __TotalPlayer_2, value); }
        }

        private string __PlayerRecStage_2;
        public string PlayerRecStage_2 {
            get { return __PlayerRecStage_2; }
            set { this.SetValue(ref __PlayerRecStage_2, value); }
        }

        private int? __TotalPlayer_3;
        public int? TotalPlayer_3 {
            get { return __TotalPlayer_3; }
            set { this.SetValue(ref __TotalPlayer_3, value); }
        }

        private string __PlayerRecStage_3;
        public string PlayerRecStage_3 {
            get { return __PlayerRecStage_3; }
            set { this.SetValue(ref __PlayerRecStage_3, value); }
        }

        private int? __TotalPokerTran;
        public int? TotalPokerTran {
            get { return __TotalPokerTran; }
            set { this.SetValue(ref __TotalPokerTran, value); }
        }

        private Visibility __VisLabel_1;
        public Visibility VisLabel_1 {
            get { return __VisLabel_1; }
            set { this.SetValue(ref __VisLabel_1, value); }
        }

        private Visibility __VisLabel_2;
        public Visibility VisLabel_2 {
            get { return __VisLabel_2; }
            set { this.SetValue(ref __VisLabel_2, value); }
        }

        private Visibility __VisLabel_3;
        public Visibility VisLabel_3 {
            get { return __VisLabel_3; }
            set { this.SetValue(ref __VisLabel_3, value); }
        }

        private Visibility __VisLabel_4;
        public Visibility VisLabel_4 {
            get { return __VisLabel_4; }
            set { this.SetValue(ref __VisLabel_4, value); }
        }


        private string __LabelColor_1;
        public string LabelColor_1 {
            get { return __LabelColor_1; }
            set { this.SetValue(ref __LabelColor_1, value); }
        }


        private string __LabelColor_2;
        public string LabelColor_2 {
            get { return __LabelColor_2; }
            set { this.SetValue(ref __LabelColor_2, value); }
        }


        private string __LabelColor_3;
        public string LabelColor_3 {
            get { return __LabelColor_3; }
            set { this.SetValue(ref __LabelColor_3, value); }
        }





















    }


}
