using RollsMary.Data.DataContext.BaseContext;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {
    [DataContract]
    public class SetUserRp : BaseRp {
        [DataMember]
        public int wData { get; set; }
    }
}