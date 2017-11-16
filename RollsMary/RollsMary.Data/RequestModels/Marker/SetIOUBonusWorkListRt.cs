using RollsMary.Data.DataContext.MarkerContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class SetIOUBonusWorkListRt : BaseRt {

        [DataMember]
        public GetIOUBonusWorkListResult pData { get; set; }
    }
}