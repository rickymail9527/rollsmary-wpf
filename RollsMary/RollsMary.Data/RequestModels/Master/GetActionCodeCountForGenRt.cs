using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetActionCodeCountForGenRt {

        [DataMember]
        public string pActionCode { get; set; }
    }
}