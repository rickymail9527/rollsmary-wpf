using GalaSoft.MvvmLight.Messaging;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Base.Model {

    public class CountDownMessage : MessageBase {
        public long? AgentLock_RowID { get; set; }
        public bool IsStopCountDown { get; set; }

        public string AgentCode_Display { get; set; }

        private int __timeoutInseconds = 10;

        /// <summary>
        /// 基本120秒 120
        /// </summary>
        public int timeoutInseconds { get { return __timeoutInseconds; } set { __timeoutInseconds = value; } }
    }
}