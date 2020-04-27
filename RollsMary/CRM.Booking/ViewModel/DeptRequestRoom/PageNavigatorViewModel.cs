using Microstar.Navigator.MvvmSharp;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class PageNavigatorViewModel : MvvmObserver {
        private int __pageNum;
        public int PageNum {
            get { return __pageNum; }
            set {
                __pageNum = value;
                // 無論頁碼值是否改變，都執行此語句
                if (value > 0)
                    this.NotifyPropertyChanged(nameof(PageNum));
            }
        }

        private int __pageSize = 20;
        public int PageSize {
            get { return __pageSize; }
            set { this.SetValue(ref __pageSize, value); }
        }

        private int __totalRecord;
        public int TotalRecord {
            get { return __totalRecord; }
            set { this.SetValue(ref __totalRecord, value); }
        }

        public void Reset() {
            __pageNum = 1;
        }
    }
}
