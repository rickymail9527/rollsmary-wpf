using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetMOpFollowShiftLstRt : BaseListRt {
        [DataMember]
        public string pIsUnlimited { get; set; }
        [DataMember]
        public string pStatus { get; set; }
    }
}

