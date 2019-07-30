using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Core {
    [DataContract]
    public class GetDeptNoticficationListRt : BaseListRt {
        [DataMember]
        public long pFmDeptRid { get; set; }
        [DataMember]
        public long pToDeptRid { get; set; }
        [DataMember]
        public char pStatus { get; set; }
        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public int pToCompNo { get; set; }
    }
}
