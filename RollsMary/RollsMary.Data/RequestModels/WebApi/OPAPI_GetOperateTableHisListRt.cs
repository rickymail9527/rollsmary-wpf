using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class OPAPI_GetOperateTableHisListRt : BaseRt {
        [DataMember]
        public long? operate_tran_rid { get; set; }
    }
}
