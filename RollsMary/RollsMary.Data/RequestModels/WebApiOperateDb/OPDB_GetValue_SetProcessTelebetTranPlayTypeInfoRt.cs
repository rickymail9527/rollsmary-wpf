using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_GetValue_SetProcessTelebetTranPlayTypeInfoRt : BaseRt {
        [DataMember]
        public string pOperateRefNo { get; set; }
    }
}
