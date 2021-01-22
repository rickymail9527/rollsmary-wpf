using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class SetUserRt : BaseRt {

        [DataMember]
        public GetUsrResult pUsr { get; set; }
    }
}