using Newtonsoft.Json;
using System;
using System.Xml.Serialization;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNTrip {
    [JsonObject]
    [Serializable]
    [XmlRoot("Filter")]
    public class GetHotelRoomPriceLstRt {
        [JsonProperty("region")]
        [XmlAttribute]
        public string pRegion { get; set; }

        [JsonProperty("hotelRid")]
        [XmlAttribute]
        public long pHotelRid { get; set; }

        [JsonProperty("roomRid")]
        [XmlAttribute]
        public long pRoomRid { get; set; }
    }

    [JsonObject]
    public class GetHotelRoomPriceLstRp : SUNTripResponseBase {
        [JsonProperty("result")]
        [XmlArray("HotelLst"), XmlArrayItem("Hotel")]
        public HotelModel[] HotelLst { get; set; }

        [JsonObject]
        public class HotelModel {
            [JsonProperty("hotelRid")]
            [XmlAttribute]
            public long RowID { get; set; }

            [JsonProperty("hotelCode")]
            [XmlAttribute]
            public string wCode { get; set; }

            [JsonProperty("hotelName_tw")]
            [XmlAttribute]
            public string wCName { get; set; }

            [JsonProperty("hotelName_en")]
            [XmlAttribute]
            public string wEName { get; set; }

            [JsonProperty("hotelName_jp")]
            [XmlAttribute]
            public string wJName { get; set; }

            [JsonProperty("hotelName_th")]
            [XmlAttribute]
            public string wTName { get; set; }

            [JsonProperty("hotelName_kr")]
            [XmlAttribute]
            public string wKName { get; set; }

            [JsonProperty("region")]
            [XmlAttribute]
            public string wRegion { get; set; }

            [JsonProperty("location")]
            [XmlAttribute]
            public string wLocation { get; set; }

            [JsonProperty("currency")]
            [XmlAttribute]
            public string wCurrCode { get; set; }

            [JsonProperty("address")]
            [XmlAttribute]
            public string wAddress { get; set; }

            [JsonProperty("sorting")]
            [XmlAttribute]
            public int wSeqNo { get; set; }

            [JsonProperty("wifi")]
            [XmlAttribute]
            public string wHasWIFI { get; set; }

            [JsonProperty("xbr")]
            [XmlAttribute]
            public string wNeedEntrancePaper { get; set; }

            [JsonProperty("xbrDesc")]
            [XmlAttribute]
            public string wEntrancePaperTips { get; set; }

            [JsonProperty("remark")]
            [XmlAttribute]
            public string wRemark { get; set; }

            [JsonProperty("smsRemark")]
            [XmlAttribute]
            public string wSmsRemark { get; set; }

            [JsonProperty("cscounter")]
            [XmlAttribute]
            public string wCSCounter { get; set; }

            [JsonProperty("focounter")]
            [XmlAttribute]
            public string wFOCounter { get; set; }

            [JsonProperty("cscounterDesc")]
            [XmlAttribute]
            public string wRoomServiceDesc { get; set; }

            [JsonProperty("focounterDesc")]
            [XmlAttribute]
            public string wHotelDesktopDesc { get; set; }

            [JsonProperty("nameRequired")]
            [XmlAttribute]
            public string wNeedPassengerName { get; set; }

            [JsonProperty("idNoRequired")]
            [XmlAttribute]
            public string wNeedPassengerID { get; set; }

            [JsonProperty("bdateRequired")]
            [XmlAttribute]
            public string wNeedPassengerBirthday { get; set; }

            [JsonProperty("idRequired")]
            [XmlAttribute]
            public string wNeedUploadID { get; set; }

            [JsonProperty("immediate")]
            [XmlAttribute]
            public string wUploadIDImmediately { get; set; }

            [JsonProperty("noOfRoomPerId")]
            [XmlAttribute]
            public int wRoomQtyOfPerID { get; set; }

            [JsonProperty("deductionCounter")]
            [XmlAttribute]
            public string wDebitCounter { get; set; }

            [JsonProperty("room")]
            [XmlArray("RoomLst"), XmlArrayItem("Room")]
            public RoomModel[] RoomLst { get; set; }
        }

        [JsonObject]
        public class RoomModel {
            [JsonProperty("roomRid")]
            [XmlAttribute]
            public long RowID { get; set; }

            [JsonProperty("roomCode")]
            [XmlAttribute]
            public string wCode { get; set; }

            [JsonProperty("roomType_tw")]
            [XmlAttribute]
            public string wCName { get; set; }

            [JsonProperty("roomType_en")]
            [XmlAttribute]
            public string wEName { get; set; }

            [JsonProperty("roomType_jp")]
            [XmlAttribute]
            public string wJName { get; set; }

            [JsonProperty("roomType_th")]
            [XmlAttribute]
            public string wTName { get; set; }

            [JsonProperty("roomType_kr")]
            [XmlAttribute]
            public string wKName { get; set; }

            [JsonProperty("personLimit")]
            [XmlAttribute]
            public int wMaxPeopleQty { get; set; }

            [JsonProperty("bedType")]
            [XmlElement("BedType")]
            public BedTypeModel BedType { get; set; }

            [JsonProperty("breakfast")]
            [XmlAttribute]
            public string wIncludeBreakfast { get; set; }

            [JsonProperty("bedAddOn")]
            [XmlAttribute]
            public string wExtBedType { get; set; }

            [JsonProperty("roomSize")]
            [XmlAttribute]
            public double wRoomArea { get; set; }

            [JsonProperty("allOpenDeposit")]
            [XmlAttribute]
            public double wAllOpenDeposit { get; set; }

            [JsonProperty("allLockDeposit")]
            [XmlAttribute]
            public double wAllLockDeposit { get; set; }

            [JsonProperty("isFreeMinibar")]
            [XmlAttribute]
            public string wIsMinibarFree { get; set; }

            [JsonProperty("isLockMinibar")]
            [XmlAttribute]
            public string wIsMinibarLock { get; set; }

            [JsonProperty("isSmoke")]
            [XmlAttribute]
            public string wIsSmoking { get; set; }

            [JsonProperty("isNotSmoke")]
            [XmlAttribute]
            public string wIsNoSmoking { get; set; }

            [JsonProperty("roomShortDescription")]
            [XmlElement("Introduction")]
            public IntroductionModel Introduction { get; set; }

            [JsonProperty("roomCDescription")]
            [XmlElement("Description")]
            public DescriptionModel Description { get; set; }

            [JsonProperty("tnc")]
            [XmlElement("Condition")]
            public ConditionModel Condition { get; set; }

            [JsonProperty("roomPrice")]
            [XmlArray("PriceLst"), XmlArrayItem("Price")]
            public RoomPriceModel[] RoomPriceLst { get; set; }
        }

        public class BedTypeModel {
            [JsonProperty("code")]
            [XmlAttribute]
            public string wCode { get; set; }

            [JsonProperty("zh_tw")]
            [XmlAttribute]
            public string wCName { get; set; }

            [JsonProperty("en")]
            [XmlAttribute]
            public string wEName { get; set; }
        }

        public class IntroductionModel {
            [JsonProperty("zh_tw")]
            [XmlAttribute]
            public string wCRoomIntroduction { get; set; }

            [JsonProperty("en")]
            [XmlAttribute]
            public string wERoomIntroduction { get; set; }
        }

        public class DescriptionModel {
            [JsonProperty("zh_tw")]
            [XmlAttribute]
            public string wCRoomDescription { get; set; }

            [JsonProperty("en")]
            [XmlAttribute]
            public string wERoomDescription { get; set; }
        }

        public class ConditionModel {
            [JsonProperty("zh_tw")]
            [XmlAttribute]
            public string wCRoomCondition { get; set; }

            [JsonProperty("en")]
            [XmlAttribute]
            public string wERoomCondition { get; set; }
        }

        public class RoomPriceModel {
            [JsonProperty("roomPriceRid")]
            [XmlAttribute]
            public long RowID { get; set; }

            [JsonProperty("roomRid")]
            [XmlAttribute]
            public long wRoomRid { get; set; }

            [JsonProperty("type")]
            [XmlAttribute]
            public string wType { get; set; }

            [JsonProperty("dateFrom")]
            [XmlAttribute]
            public string wStartDate { get; set; }

            [JsonProperty("dateTo")]
            [XmlAttribute]
            public string wEndDate { get; set; }

            [JsonProperty("currency")]
            [XmlAttribute]
            public string wCurrCode { get; set; }

            [JsonProperty("monday")]
            [XmlAttribute]
            public double wMonRoomPrice { get; set; }

            [JsonProperty("tuesday")]
            [XmlAttribute]
            public double wTueRoomPrice { get; set; }

            [JsonProperty("wednesday")]
            [XmlAttribute]
            public double wWedRoomPrice { get; set; }

            [JsonProperty("thursday")]
            [XmlAttribute]
            public double wThuRoomPrice { get; set; }

            [JsonProperty("friday")]
            [XmlAttribute]
            public double wFriRoomPrice { get; set; }

            [JsonProperty("saturday")]
            [XmlAttribute]
            public double wSatRoomPrice { get; set; }

            [JsonProperty("sunday")]
            [XmlAttribute]
            public double wSunRoomPrice { get; set; }
        }
    }
}
