using GalaSoft.MvvmLight.Messaging;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Base.Model {

    public class DialogMessage : MessageBase {
        public DialogType dialogType { get; set; }

        public string Message { get; set; }

        public string Title { get; set; }

        private int __timeoutInMilliseconds = 6000;

        /// <summary>
        /// 最長15秒15000 基本6秒 6000
        /// </summary>
        public int timeoutInMilliseconds { get { return __timeoutInMilliseconds; } set { __timeoutInMilliseconds = value; } }

        public bool PopupCloseMsg { get; set; }
    }
}