using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class GetDocumentLstRt : BaseListRt {
        [DataMember]
        public int? pCompNo { get; set; }
    }
}
