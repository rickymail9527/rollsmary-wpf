using RollsMary.Data.DataContext.OperateDbContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.OperateDb {

    [DataContract]
    public class GetOperateTranSeqSectionSiteRp : BaseListRp {

        [DataMember]
        public List<GetOperateTranSeqSectionSiteResult> wLst { get; set; }
    }
}