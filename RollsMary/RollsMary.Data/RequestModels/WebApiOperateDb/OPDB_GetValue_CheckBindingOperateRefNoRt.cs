using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_GetValue_CheckBindingOperateRefNoRt : BaseRt {
        [DataMember]
        public string pOperateRefNo { get; set; }
        [DataMember]
        public decimal pHoldAmt { get; set; }
    }
}
