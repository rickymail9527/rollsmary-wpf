using RollsMary.Marketing.CRMMarketingService;
using System.Threading.Tasks;

namespace RollsMary.Marketing.Service {
    public interface ICRMMarketingRepository {

        #region "送禮/特批"
        GetGiftLstRp GetGiftLst(GetGiftLstRt pRt);
        Task<GetGiftLstRp> GetGiftLstAsync(GetGiftLstRt pRt);
        GetGiftRp GetGift(GetGiftRt pRt);
        Task<GetGiftRp> GetGiftAsync(GetGiftRt pRt);
        GetBookingRoomByBookingRidRp GetBookingRoomByBookingRid(GetBookingRoomByBookingRidRt GetBookingRoomByBookingRidRt);
        SetGiftRp SetGift(SetGiftRt pRt);
        Task<SetGiftRp> SetGiftAsync(SetGiftRt pRt);
        GetRptGiftRp GetRptGift(GetRptGiftRt pRt);
        #endregion

    }
}


