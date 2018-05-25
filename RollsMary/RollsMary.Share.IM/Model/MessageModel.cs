using RollsMary.Base.ViewModel;
using System;
using System.Windows.Controls;
using System.Windows.Media;

namespace RollsMary.Share.IM.Model {
    public class MessageModel : MvvmObserver {
        public MessageModel(string userId, MessageType messageType) {
            this.UserId = userId;
            this.MessageType = messageType;
        }

        public string UserId { get; }

        public string UserName { get; set; }

        public string UserIcon { get; set; }

        public string DeptColor { get; set; }

        public string DeptCd { get; set; }

        public string DeptName { get; set; }

        public SolidColorBrush BgColor { get; set; }

        public DateTime MessageDateTime { get; set; } = DateTime.Now;

        public MessageType MessageType { get; }

        public string Message { get; set; }

        public Image Image { get; set; }
    }

    public enum MessageType : byte {
        Text,
        Image
    }
}
