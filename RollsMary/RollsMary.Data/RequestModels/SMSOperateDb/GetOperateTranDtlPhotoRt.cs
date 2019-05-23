using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class GetOperateTranDtlPhotoRt : BaseRt {

        [DataMember]
        public long pOperateTranDtlRID { get; set; }
    }
}