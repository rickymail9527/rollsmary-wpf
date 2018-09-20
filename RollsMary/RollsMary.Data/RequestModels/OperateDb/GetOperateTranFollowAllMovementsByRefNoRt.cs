using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranFollowAllMovementsByRefNoRt : Share.Models.BaseRt {

        [DataMember]
        public string pRefNo { get; set; }
    }
}