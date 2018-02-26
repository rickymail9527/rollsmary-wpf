using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_GetRowID_UpdateRollTranDtlOperateRt : BaseRt {

        [DataMember]
        public string pRefNo { get; set; }
    }
}
