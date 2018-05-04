using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Base {
    public class GetDeptCommunicationListRt : BaseListRt {
        [DataMember]
        public string pFunctionCd { get; set; }
        [DataMember]
        public long pRefRid { get; set; }
        [DataMember]
        public char pStatus { get; set; }
        [DataMember]
        public int pCompNo { get; set; }
    }
}
