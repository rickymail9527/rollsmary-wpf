using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranDtl_PLACERt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }     
    }




}
