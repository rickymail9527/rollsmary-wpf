using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class ActionOperateTranDtlPhotoRt : BaseRt {

        [DataMember]
        public long pOperateTranDtlRID { get; set; }

        [DataMember]
        public byte[] pData { get; set; }
    }
}