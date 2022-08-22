using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling
{

    [DataContract]
    public class GetRollingCenterPitLstRt : BaseListRt
    {

        [DataMember]
        public string pJson { get; set; }

       
    }
}