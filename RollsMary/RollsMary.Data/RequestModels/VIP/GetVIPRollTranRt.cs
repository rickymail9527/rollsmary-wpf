using RollsMary.Data.DataContext.VIPContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.VIP {
    public class GetVIPRollTranRt : BaseListRt {
        [DataMember]
        public string pAgendCodeIn { get; set; }
        [DataMember]
        public int pPageNum { get; set; }
        [DataMember]
        public int pPageSize { get; set; }
    }

  

}
