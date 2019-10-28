using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement
{
    [DataContract]
    public class GetAgentWynnPointSpecialSetByRowIDRt : BaseListRt
    {
        [DataMember]
        public long pRowID { get; set; }
    }
}
