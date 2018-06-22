using Microstar.Navigator.MvvmSharp;
using System;
using System.Collections.ObjectModel;

namespace RollsMary.VIP.ViewModel.Birthday {
    public sealed class BirthdayDtlViewModel : MvvmObserver {
        public BirthdayDtlViewModel(long pRowID) {
            this.RowID = pRowID;
        }

        public long RowID { get; private set; }

        private long __followDeptRid;
        public long FollowDeptRid {
            get { return __followDeptRid; }
            set { this.SetValue(ref __followDeptRid, value); }
        }

        private string __followDeptCd;
        public string FollowDeptCd {
            get { return __followDeptCd; }
            set { this.SetValue(ref __followDeptCd, value); }
        }

        private string __followDeptColor = "#f5a623";
        public string FollowDeptColor {
            get { return __followDeptColor; }
            set { this.SetValue(ref __followDeptColor, value); }
        }

        private string __giftTypeCd;
        public string GiftTypeCd {
            get { return __giftTypeCd; }
            set { this.SetValue(ref __giftTypeCd, value); }
        }

        private string __agentCodeIn;
        public string AgentCodeIn {
            get { return __agentCodeIn; }
            set { this.SetValue(ref __agentCodeIn, value); }
        }

        private string __agentCode_display;
        public string AgentCode_Display {
            get { return __agentCode_display; }
            set { this.SetValue(ref __agentCode_display, value); }
        }

        private string __agentName;
        public string AgentName {
            get { return __agentName; }
            set { this.SetValue(ref __agentName, value); }
        }

        private string __agentIdentity;
        public string AgentIdentity {
            get { return __agentIdentity; }
            set { this.SetValue(ref __agentIdentity, value); }
        }

        private string __personName;
        public string PersonName {
            get { return __personName; }
            set { this.SetValue(ref __personName, value); }
        }

        private string __approvedStatus;
        public string ApprovedStatus {
            get { return __approvedStatus; }
            set { this.SetValue(ref __approvedStatus, value); }
        }

        private string __giftStatus;
        public string GiftStatus {
            get { return __giftStatus; }
            set { this.SetValue(ref __giftStatus, value); }
        }

        private DateTime __birthday;
        public DateTime Birthday {
            get { return __birthday; }
            set { this.SetValue(ref __birthday, value); }
        }

        private DateTime? __presetGiftDt;
        public DateTime? PresetGiftDt {
            get { return __presetGiftDt; }
            set { this.SetValue(ref __presetGiftDt, value); }
        }

        private bool __isEditabled = true;
        public bool IsEditabled {
            get { return __isEditabled; }
            set { this.SetValue(ref __isEditabled, value); }
        }

        private bool __isEdit = true;
        public bool IsEdit {
            get { return __isEdit; }
            set { this.SetValue(ref __isEdit, value); }
        }

        private ObservableCollection<BirthdayGiftDtlViewModel> __birthdayGiftLst;
        public ObservableCollection<BirthdayGiftDtlViewModel> BirthdayGiftLst {
            get { return __birthdayGiftLst ?? (__birthdayGiftLst = new ObservableCollection<BirthdayGiftDtlViewModel>()); }
        }

        private void SetRowID(long pRowID) {
            this.RowID = pRowID;
        }
    }
}
