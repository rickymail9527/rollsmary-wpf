using RollsMary.Data.DataContext.MarkerContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marker {
    /// <summary>
    /// 
    /// </summary>
    [DataContract]
    public class GetIOUPenalty_Grp_FirstRow_MarkerRp : BaseRp {
        [DataMember]
        public GetIOUPenalty_Grp_FirstRow_MarkerResult wLst { get; set; }
    }
}