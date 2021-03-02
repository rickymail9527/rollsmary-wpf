using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetIOUTran_Base_GroupIOURt : BaseRt {

        [DataMember]
        public string pRowIDCSV { get; set; }

    }
}