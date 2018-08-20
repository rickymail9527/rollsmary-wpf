using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class GetFloorPlanRt : BaseListRt {

        [DataMember]
        public int pCompNo { get; set; }

        [DataMember]
        public string pType { get; set; }

        [DataMember]
        public string pSeatType { get; set; }

        [DataMember]
        public bool pIsShowCustNoIn { get; set; }

        [DataMember]
        public bool pIsShowCustInTable { get; set; }

        [DataMember]
        public bool pIsShowCustInLobby { get; set; }

        [DataMember]
        public bool pIsShowPlaceSeat { get; set; }

        [DataMember]
        public string pTableCodeIn { get; set; }

        [DataMember]
        public string pRoomCName { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }

        [DataMember]
        public string pPlaceExcludeLineGrp { get; set; }

        [DataMember]
        public long? pFollowStaffRid { get; set; }

    }
}