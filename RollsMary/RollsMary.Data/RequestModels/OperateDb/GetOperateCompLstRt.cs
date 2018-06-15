using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateCompLstRt : BaseListRt {

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pStatus { get; set; }

        [DataMember]
        public string pIsSys { get; set; }

        [DataMember]
        public string pCompName { get; set; }

        [DataMember]
        public string pIsOutSide { get; set; }
        [DataMember]
        public string pIsOperateComp { get; set; }

    }
}
