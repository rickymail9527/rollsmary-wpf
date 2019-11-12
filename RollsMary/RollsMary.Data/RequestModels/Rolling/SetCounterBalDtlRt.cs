using RollsMary.Data.DataContext.RollingContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class SetCounterBalDtlRt : BaseRt {

        [DataMember]
        public GetCounterBalDtlResult pData { get; set; }
    }
}