using GalaSoft.MvvmLight.Messaging;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Base.Model {

    public class CountDownCloseMessage : MessageBase {
        public long? AgentLock_RowID { get; set; }
    }
}