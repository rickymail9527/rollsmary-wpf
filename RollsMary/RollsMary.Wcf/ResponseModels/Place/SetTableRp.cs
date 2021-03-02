using System.Collections.Generic;
using System.Runtime.Serialization;
using RollsMary.Data.DataContext.PlaceContext;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class SetTableRp : BaseListRp {

        [DataMember]
        public SetTableResult wLst { get; set; }
    }
}