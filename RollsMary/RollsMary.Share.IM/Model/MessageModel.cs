
using RollsMary.Share.IM.IMChatService;
using RollsMary.Share.IM.ViewModel;
using System;
using System.Collections.Generic;
using System.Windows.Documents;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace RollsMary.Share.IM.Model {
    public class MessageModel : MvvmObserver {
        public MessageModel(string userId, MessageType messageType) {
            this.UserId = userId;
            this.MessageType = messageType;
        }

        public string[] PhotoIDs { get; set; }

        public IEnumerable<eFile> Files { get; set; }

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

        public FlowDocument MessageDoc { get; set; }

        private BitmapSource __image;
        public BitmapSource Image {
            get { return __image; }
            set { SetValue(ref __image, value); }
        }
    }

    public enum MessageType : byte {
        Text,
        Image
    }
}
