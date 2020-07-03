using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Master {
    public class GetCompWinLossCompLstRt : BaseListRt {

        [DataMember]
        public string pCName { get; set; }

        [DataMember]
        public string pCode { get; set; }
    }
}
