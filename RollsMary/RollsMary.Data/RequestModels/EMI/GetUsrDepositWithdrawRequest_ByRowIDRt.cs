using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.EMI {

    [DataContract]
    public class GetUsrDepositWithdrawRequest_ByRowIDRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }
    }
}