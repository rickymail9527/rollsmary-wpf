using Microstar.Navigator.MvvmSharp;
using System.Windows.Media;

namespace RollsMary.VIP.Model {
    public class CalendarModel : MvvmObserver {
        private string __giftTitle_001;
        public string GiftTitle_001 {
            get { return __giftTitle_001; }
            set { this.SetValue(ref __giftTitle_001, value); }
        }

        private SolidColorBrush __giftColor_001;
        public SolidColorBrush GiftColor_001 {
            get { return __giftColor_001; }
            set { this.SetValue(ref __giftColor_001, value); }
        }

        private string __giftTitle_002;
        public string GiftTitle_002 {
            get { return __giftTitle_002; }
            set { this.SetValue(ref __giftTitle_002, value); }
        }

        private SolidColorBrush __giftColor_002;
        public SolidColorBrush GiftColor_002 {
            get { return __giftColor_002; }
            set { this.SetValue(ref __giftColor_002, value); }
        }

        private string __giftTitle_003;
        public string GiftTitle_003 {
            get { return __giftTitle_003; }
            set { this.SetValue(ref __giftTitle_003, value); }
        }

        private SolidColorBrush __giftColor_003;
        public SolidColorBrush GiftColor_003 {
            get { return __giftColor_003; }
            set { this.SetValue(ref __giftColor_003, value); }
        }


        // 生日總人數
        public int TotalCount => this.TotalCount_001 + this.TotalCount_002 + this.TotalCount_003;

        private int __totalCount_001;
        public int TotalCount_001 {
            get { return __totalCount_001; }
            set {
                this.SetValue(ref __totalCount_001, value);
                this.NotifyPropertyChanged(nameof(TotalCount));
            }
        }

        private int __totalCount_002;
        public int TotalCount_002 {
            get { return __totalCount_002; }
            set {
                this.SetValue(ref __totalCount_002, value);
                this.NotifyPropertyChanged(nameof(TotalCount));
            }
        }

        private int __totalCount_003;
        public int TotalCount_003 {
            get { return __totalCount_003; }
            set {
                this.SetValue(ref __totalCount_003, value);
                this.NotifyPropertyChanged(nameof(TotalCount));
            }
        }

        // 需送（禮物 + 禮券）
        public int ApprovedCount => this.ApprovedCount_002 + this.ApprovedCount_003;

        private int __approvedCount_002;
        public int ApprovedCount_002 {
            get { return __approvedCount_002; }
            set {
                this.SetValue(ref __approvedCount_002, value);
                this.NotifyPropertyChanged(nameof(ApprovedCount));
            }
        }

        private int __approvedCount_003;
        public int ApprovedCount_003 {
            get { return __approvedCount_003; }
            set {
                this.SetValue(ref __approvedCount_003, value);
                this.NotifyPropertyChanged(nameof(ApprovedCount));
            }
        }

        // 未送
        public int UnSendCount => this.UnSendCount_002 + this.UnSendCount_003;

        private int __unSendCount_002;
        public int UnSendCount_002 {
            get { return __unSendCount_002; }
            set {
                this.SetValue(ref __unSendCount_002, value);
                this.NotifyPropertyChanged(nameof(UnSendCount));
            }
        }

        private int __unSendCount_003;
        public int UnSendCount_003 {
            get { return __unSendCount_003; }
            set {
                this.SetValue(ref __unSendCount_003, value);
                this.NotifyPropertyChanged(nameof(UnSendCount));
            }
        }
    }
}
