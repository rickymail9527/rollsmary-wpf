

using RollsMary.Data.DataContext.AgentContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.Master {
    [DataContract]
    public class GetOperateLocationGrpLstRt : BaseListRt {


        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pTitle { get; set; }

        [DataMember]
        public Char pActive { get; set; }

        [DataMember]
        public string pType { get; set; }

      

    }
}
