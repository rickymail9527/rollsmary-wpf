using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.VIP {
    public class GetUsr_ByRowIDRt : BaseListRt {
        [DataMember]
        public long pRowID { get; set; }

    }
}
