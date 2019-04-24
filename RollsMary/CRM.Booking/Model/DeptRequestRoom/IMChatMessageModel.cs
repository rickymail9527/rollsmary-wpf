using Microstar.Navigator.MvvmSharp;
using RollsMary.Share.IM.Helper;
using System;

namespace CRM.Booking.Model.DeptRequestRoom {
    public class IMChatMessageModel : MvvmObserver {
        // 最後回覆的部門
        public string IMChatDeptColor => DeptLst.GetDeptColor(this.IMChatDept);

        // 回覆時間
        private DateTime __imChatTime;
        public DateTime IMChatTime {
            get { return __imChatTime; }
            set { this.SetValue(ref __imChatTime, value); }
        }

        // 回覆部門
        private string __imChatDept;
        public string IMChatDept {
            get { return __imChatDept; }
            set {
                this.SetValue(ref __imChatDept, value?.Trim());
                this.NotifyPropertyChanged(nameof(IMChatDeptColor));
            }
        }

        // 回覆人
        private string __imChatNickName;
        public string IMChatNickName {
            get { return __imChatNickName; }
            set { this.SetValue(ref __imChatNickName, value); }
        }

        // 最後回覆的消息
        private string __imChatMessage;
        public string IMChatMessage {
            get { return __imChatMessage; }
            set { this.SetValue(ref __imChatMessage, value); }
        }
    }
}
