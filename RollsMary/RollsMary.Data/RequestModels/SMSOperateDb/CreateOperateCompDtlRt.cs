using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.SMSOperateDb {

    [DataContract]
    public class CreateOperateCompDtlRt : BaseRt {
        //[DataMember]
        //public mOperateCompDtl pOperateCompDtl { get; set; }

        [DataMember]
        public string pOperateAppsPwd { get; set; }

        [DataMember]
        public string pOperateBidPwd { get; set; }
    }
}