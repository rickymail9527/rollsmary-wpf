using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Master {
    [DataContract]
    public class ActionRoomAllotRt : BaseRt {
        [DataMember]
        public ActionRoomAllotSubRt pResult { get; set; }       
    }
}