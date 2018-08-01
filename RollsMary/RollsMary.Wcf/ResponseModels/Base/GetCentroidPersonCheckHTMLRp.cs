using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.BaseContext;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetCentroidPersonCheckHTMLRp : BaseListRp {

        [DataMember]
        public string wHTMLStr { get; set; }
    }
}