using RollsMary.Data.DataContext.PlaceContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetTable_ByRowIdRp : BaseListRp {
        [DataMember]
        public List<GetTable_ByRowIdResult> wLst { get; set; }
    }
}
