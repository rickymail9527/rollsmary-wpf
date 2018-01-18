using RollsMary.Data.DataContext.MarkerContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    [DataContract]
    public class GetSpecialIOUTranByCage_ReturnRp :BaseListRp {
        [DataMember]
        public List<GetSpecialIOUTranByCage_ReturnResult> wLst { get; set; }
    }
}