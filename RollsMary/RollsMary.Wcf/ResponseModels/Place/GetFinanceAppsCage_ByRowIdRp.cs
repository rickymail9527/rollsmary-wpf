using RollsMary.Data.DataContext.SUNERP.PlaceContext;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Wcf.ResponseModels.Place {
    [DataContract]
    public class GetFinanceAppsCage_ByRowIdRp : BaseListRp {
        [DataMember]
        public List<GetFinanceAppsCage_ByRowIdResult> wLst { get; set; }
    }
}
