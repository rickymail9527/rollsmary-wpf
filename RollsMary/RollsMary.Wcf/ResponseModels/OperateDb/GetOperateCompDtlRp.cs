using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;


namespace RollsMary.Wcf.ResponseModels.OperateDb {
    [DataContract]
    public class GetOperateCompDtlRp : BaseListRp {

        [DataMember]
        public List<GetOperateCompDtlResult> wLst { get; set; }
    }
}