using RollsMary.Share.Models;
using System.Runtime.Serialization;
using System.Xml.Linq;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class SetSwitchCompShiftRt : BaseRt {

        [DataMember]
        public int pCompMainNo { get; set; }

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public long pUpdBy { get; set; }

       
    }
}