using Microstar.Navigator.MvvmSharp;

namespace RollsMary.VIP.Model {
    public class IMChatModel : MvvmObserver {
        // 是否打開IM版面
        private bool __isOpened;
        public bool IsOpened {
            get { return __isOpened; }
            set { this.SetValue(ref __isOpened, value); }
        }

        // 未讀數量
        private ulong __unreadMessageCount;
        public ulong UnreadMessageCount {
            get { return __unreadMessageCount; }
            set { this.SetValue(ref __unreadMessageCount, value); }
        }
    }
}
