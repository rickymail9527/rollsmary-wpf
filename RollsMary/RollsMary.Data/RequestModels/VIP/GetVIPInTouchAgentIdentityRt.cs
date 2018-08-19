using RollsMary.Data.DataContext.VIPContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.VIP {
    public class GetVIPInTouchAgentIdentityRt : BaseListRt {

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public long pTableRID { get; set; }

        [DataMember]
        public string pTableName { get; set; }


    }

  

}
