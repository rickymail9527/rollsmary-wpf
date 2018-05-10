using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.OperateDb {
    [DataContract]
    public class GetOperateTranSeqSectionSiteRt : BaseListRt {
        [DataMember]
        public long pOperateTranRID { get; set; }
    }
}

