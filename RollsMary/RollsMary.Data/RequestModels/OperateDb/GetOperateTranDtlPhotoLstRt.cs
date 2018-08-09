using System.Runtime.Serialization;
using RollsMary.Share.Models;

namespace RollsMary.Data.RequestModels.OperateDb {

    [DataContract]
    public class GetOperateTranDtlPhotoLstRt : BaseRt {
        [DataMember]
        public long pOperateTranDtlRID { get; set; }
    }
}
