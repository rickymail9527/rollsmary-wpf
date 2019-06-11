using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.IVR {

    [DataContract]
    public class SetApiAuthDoneRt : Share.Models.BaseRt {
        [DataMember]
        public long pRequestID { get; set; }

        [DataMember]
        public string pGUID { get; set; }

        [DataMember]
        public char pIsSuccess { get; set; }

        [DataMember]
        public string pQueryStr { get; set; }


    }
}