using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApiOperateDb {
    [DataContract]
    public class OPDB_GetValue_GetOperateTranDtl_PLACERt : BaseRt {
        [DataMember]
        public int pCompNo { get; set; }
    }
}
