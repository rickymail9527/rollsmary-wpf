using GalaSoft.MvvmLight.Messaging;

namespace RollsMary.Base.Model {

    public class FlowMessage : MessageBase {

        //特殊指定下個動作
        public int? pSpNextSeq { get; set; }

        public bool pIsRefresh { get; set; }

        public FlowModel pFlowModel { get; set; }
    }
}