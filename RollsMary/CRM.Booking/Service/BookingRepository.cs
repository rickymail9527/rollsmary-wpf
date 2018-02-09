using CRM.Booking.BookingService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Threading.Tasks;

namespace CRM.Booking.Service {

    public class BookingRepository : IBookingRepository {

        private BookingServiceClient CreateClient() {
            //WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            //_certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            //_certBaseBinding.Security.Message.EstablishSecurityContext = false;
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            BookingServiceClient _client = new BookingServiceClient(_certBaseBinding, ConnectionSet.CRM_BookingEndpointAddress);
            //Acs.Gz.ServiceModel.Proxy<BookingService.IBookingService>.Configure(_client);
            //BookingServiceClient _client = new BookingServiceClient(SysInfo.WCF_BINDING);
            RollsMary.Share.Utils.ConfigureCustomBinding<IBookingService>(_client);
            return _client;
        }

        #region Shop

        //Restaurant && SPA
        public SetShopRp SetShop(SetShopRt pRt, ActionType pType) {
            SetShopRp _rtn = new SetShopRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetShop(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetShopRp> GetShopAsync(GetShopRt GetShopRt) {
            GetShopRp _rtn = new GetShopRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShopAsync(GetShopRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion Shop

        #region ShowTicket

        /// <summary>
        /// Get Show ticket detail.
        /// </summary>
        /// <param name="pGetShopRt"></param>
        /// <returns></returns>
        public async Task<GetShowTicketBookingInfoRp> GetShowTicketBookingAsync(GetShowTicketBookingLstRt pGetShopRt) {
            GetShowTicketBookingInfoRp _rtn = new GetShowTicketBookingInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShowTicketBookingAsync(pGetShopRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Get Show ticket detail.
        /// </summary>
        /// <param name="pGetShopRt"></param>
        /// <returns></returns>
        public GetShowTicketBookingInfoRp GetShowTicketBooking(GetShowTicketBookingLstRt pGetShopRt) {
            GetShowTicketBookingInfoRp _rtn = new GetShowTicketBookingInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetShowTicketBooking(pGetShopRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Getshow ticket list.
        /// </summary>
        /// <param name="pGetShopRt"></param>
        /// <returns></returns>
        public async Task<GetShowTicketBookingLstRp> GetShowTicketBookingLstAsync(GetShowTicketBookingLstRt pGetShopRt) {
            GetShowTicketBookingLstRp _rtn = new GetShowTicketBookingLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetShowTicketBookingLst(pGetShopRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public ActionBookingShowTicketRp ActionBookingShowTicket(ActionBookingShowTicketRt pRt, ActionType pType) {
            ActionBookingShowTicketRp _rtn = new ActionBookingShowTicketRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionBookingShowTicket(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetShowTicketPriceByBookingShowIdRp GetShowTicketPriceByBookingShowID(GetShowTicketPriceByBookingShowIdRt pRt) {
            GetShowTicketPriceByBookingShowIdRp _rtn = new GetShowTicketPriceByBookingShowIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetShowTicketPriceByBookingShowID(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetShowTicketPriceByBookingShowIdRp> GetShowTicketPriceByBookingShowIDAsync(GetShowTicketPriceByBookingShowIdRt pRt) {
            GetShowTicketPriceByBookingShowIdRp _rtn = new GetShowTicketPriceByBookingShowIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShowTicketPriceByBookingShowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion ShowTicket

        #region LeadingBooking

        public ActionBookingLeadingRp ActionBookingLeading(ActionBookingLeadingRt pRt, ActionType pType) {
            ActionBookingLeadingRp _rtn = new ActionBookingLeadingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionBookingLeading(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBookingLeadingLstRp> GetBookingLeadingLstAsync(GetBookingLeadingLstRt pRt) {
            GetBookingLeadingLstRp _rtn = new GetBookingLeadingLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingLeadingLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetBookingLeadingLstRp GetBookingLeadingLst(GetBookingLeadingLstRt pRt) {
            GetBookingLeadingLstRp _rtn = new GetBookingLeadingLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingLeadingLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBookingLeadingRp> GetBookingLeadingAsync(GetBookingLeadingRt pRt) {
            GetBookingLeadingRp _rtn = new GetBookingLeadingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingLeadingAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetBookingLeadingRp GetBookingLeading(GetBookingLeadingRt pRt) {
            GetBookingLeadingRp _rtn = new GetBookingLeadingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingLeading(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion LeadingBooking

        #region 訊息及訂務管理

        public SetAgentSMSRp SetAgentSMS(SetAgentSMSRt pRt, ActionType pType) {
            SetAgentSMSRp _rtn = new SetAgentSMSRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAgentSMS(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion 訊息及訂務管理

        #region 消費類型管理 & 消費副類型管理

        public SetExpenseRp SetExpense(SetExpenseRt pRt, ActionType pType) {
            SetExpenseRp _rtn = new SetExpenseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetExpense(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetExpenseDtlRp SetExpenseDtl(SetExpenseDtlRt pRt, ActionType pType) {
            SetExpenseDtlRp _rtn = new SetExpenseDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetExpenseDtl(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion 消費類型管理 & 消費副類型管理

        #region 送禮/特批類型 & 副類型管理

        public SetGiftRp SetGift(SetGiftRt pRt, ActionType pType) {
            SetGiftRp _rtn = new SetGiftRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetGift(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetGiftDtlRp SetGiftDtl(SetGiftDtlRt pRt, ActionType pType) {
            SetGiftDtlRp _rtn = new SetGiftDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetGiftDtl(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIsExistsByRowIDRp> GetIsExistsByRowIDAsync(GetIsExistsByRowIDRt GetIsExistsByRowIDRt) {
            GetIsExistsByRowIDRp _rtn = new GetIsExistsByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIsExistsByRowIDAsync(GetIsExistsByRowIDRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion 送禮/特批類型 & 副類型管理

        #region 取票地點管理

        public SetPickUpPlaceRp SetPickUpPlace(SetPickUpPlaceRt pRt, ActionType pType) {
            SetPickUpPlaceRp _rtn = new SetPickUpPlaceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetPickUpPlace(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion 取票地點管理

        #region 船票航線地點管理

        public SetPierRp SetPier(SetPierRt pRt, ActionType pType) {
            SetPierRp _rtn = new SetPierRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetPier(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion 船票航線地點管理

        #region 船票航線管理

        public SetTransportRp SetTransport(SetTransportRt pRt, ActionType pType) {
            SetTransportRp _rtn = new SetTransportRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTransport(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion 船票航線管理

        #region 船票紀錄

        public SetTicket_GenerateRp SetTicket_Generate(SetTicket_GenerateRt pRt, ActionType pType) {
            SetTicket_GenerateRp _rtn = new SetTicket_GenerateRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTicket_Generate(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetTicketRp SetTicket(SetTicketRt pRt, ActionType pType) {
            SetTicketRp _rtn = new SetTicketRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTicket(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion 船票紀錄

        #region 旅行社管理

        public SetTravelAgencyRp SetTravelAgency(SetTravelAgencyRt pRt, ActionType pType) {
            SetTravelAgencyRp _rtn = new SetTravelAgencyRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTravelAgency(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTravelAgencyInvoiceRp GetTravelAgencyInvoice(GetTravelAgencyInvoiceRt pRt) {
            GetTravelAgencyInvoiceRp _rtn = new GetTravelAgencyInvoiceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTravelAgencyInvoice(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTravelAgencyInvoiceRp> GetTravelAgencyInvoiceAsync(GetTravelAgencyInvoiceRt pRt) {
            GetTravelAgencyInvoiceRp _rtn = new GetTravelAgencyInvoiceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTravelAgencyInvoiceAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion 旅行社管理

        #region Activity Log

        public async Task<GetActivityLogRp> GetActivityLogAsync(GetActivityLogRt GetActivityLogRt) {
            GetActivityLogRp _rtn = new GetActivityLogRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetActivityLogAsync(GetActivityLogRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetActivityLogRp GetActivityLog(GetActivityLogRt GetActivityLogRt) {
            GetActivityLogRp _rtn = new GetActivityLogRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetActivityLog(GetActivityLogRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion Activity Log

        #region Additional Expense

        public async Task<GetAdditionalExpensesByRowIdRp> GetAdditionalExpensesByRowIdAsync(GetAdditionalExpensesByRowIdRt getAdditionalExpensesByRowIdRt) {
            var response = new GetAdditionalExpensesByRowIdRp();
            using (var client = CreateClient()) {
                try {
                    response = await client.GetAdditionalExpensesByRowIdAsync(getAdditionalExpensesByRowIdRt);
                } catch (Exception e) {
                    throw e;
                }
            }
            return response;
        }

        public async Task<GetAdditionalExpensesByBookingIdRp> GetAdditionalExpensesByBookingIdAsync(GetAdditionalExpensesByBookingIdRt getAdditionalExpensesByBookingIdRt) {
            GetAdditionalExpensesByBookingIdRp _rtn = new GetAdditionalExpensesByBookingIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAdditionalExpensesByBookingIdAsync(getAdditionalExpensesByBookingIdRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAdditionalExpensesByBookingIdRp GetAdditionalExpensesByBookingId(GetAdditionalExpensesByBookingIdRt getAdditionalExpensesByBookingIdRt) {
            GetAdditionalExpensesByBookingIdRp _rtn = new GetAdditionalExpensesByBookingIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAdditionalExpensesByBookingId(getAdditionalExpensesByBookingIdRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Get additional expense detail.
        /// </summary>
        /// <param name="getAdditionalExpensesRt"></param>
        /// <returns></returns>
        public GetAdditionalExpenseRp GetAdditionalExpense(GetAdditionalExpenseRt getAdditionalExpensesRt) {
            GetAdditionalExpenseRp _rtn = new GetAdditionalExpenseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAdditionalExpense(getAdditionalExpensesRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Get additional expense detail async.
        /// </summary>
        /// <param name="getAdditionalExpensesRt"></param>
        /// <returns></returns>
        public async Task<GetAdditionalExpenseRp> GetAdditionalExpenseAsync(GetAdditionalExpenseRt getAdditionalExpensesRt) {
            GetAdditionalExpenseRp _rtn = new GetAdditionalExpenseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAdditionalExpenseAsync(getAdditionalExpensesRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Get additional expense list.
        /// </summary>
        /// <param name="getAdditionalExpenseRt"></param>
        /// <returns></returns>
        public GetAdditionalExpenseLstRp GetAdditionalExpenseLst(GetAdditionalExpenseRt getAdditionalExpenseRt) {
            using (var _client = CreateClient()) {
                return _client.GetAdditionalExpenseLst(getAdditionalExpenseRt);
            }
        }

        public ActionBookingAdditionalExpensesRp ActionBookingAdditionalExpenses(ActionBookingAdditionalExpensesRt pRt, long bookingId, ActionType pType) {
            ActionBookingAdditionalExpensesRp _rtn = new ActionBookingAdditionalExpensesRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionBookingAdditionalExpenses(pRt, bookingId, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion Additional Expense

        #region Room Additional expense

        public GetRoomExpensesByRoomBookingIdRp GetRoomExpensesByRoomBookingId(GetRoomExpensesByRoomBookingIdRt getAdditionalExpensesByBookingId) {
            GetRoomExpensesByRoomBookingIdRp _rtn = new GetRoomExpensesByRoomBookingIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRoomExpensesByRoomBookingId(getAdditionalExpensesByBookingId);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion Room Additional expense

        public GetAirportListForBookingRp GetAirportList(GetAirportListForBookingRt pRt) {
            GetAirportListForBookingRp _rtn = new GetAirportListForBookingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAirportList(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTravelAgencyListRp GetTravelAgencyList(GetTravelAgencyListRt pRt) {
            GetTravelAgencyListRp _rtn = new GetTravelAgencyListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTravelAgencyList(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAirportListForBookingRp> GetAirportListAsync(GetAirportListForBookingRt pRt) {
            GetAirportListForBookingRp _rtn = new GetAirportListForBookingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAirportListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTravelAgencyListRp> GetTravelAgencyListAsync(GetTravelAgencyListRt pRt) {
            GetTravelAgencyListRp _rtn = new GetTravelAgencyListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTravelAgencyListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCasinoByPersonRp GetCasinoByPerson(GetCasinoByPersonRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetCasinoByPerson(pRt);
            }
        }

        #region Hotel Dily Check In Record

        public GetHotelDailyCheckInRecordRp GetHotelDailyCheckInRecordList(GetHotelDailyCheckInRecordListRt pRt) {
            GetHotelDailyCheckInRecordRp _rtn = new GetHotelDailyCheckInRecordRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetHotelDailyCheckInRecordList(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetHotelDailyCheckInRecordRp> GetHotelDailyCheckInRecordListAsync(GetHotelDailyCheckInRecordListRt pRt) {
            GetHotelDailyCheckInRecordRp _rtn = new GetHotelDailyCheckInRecordRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetHotelDailyCheckInRecordListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetHotelDailyCheckInRecordRp SetHotelDailyCheckInRecord(SetHotelDailyCheckInRecordRt pRt, ActionType pType) {
            SetHotelDailyCheckInRecordRp _rtn = new SetHotelDailyCheckInRecordRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetHotelDailyCheckInRecord(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion Hotel Dily Check In Record

        #region Hotel Change Check In

        public GetHotelChangeByBookingRoomIdRp GetHotelChangeByBookingRoomId(GetHotelChangeByBookingRoomIdRt pRt) {
            GetHotelChangeByBookingRoomIdRp _rtn = new GetHotelChangeByBookingRoomIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetHotelChangeByBookingRoomId(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetHotelChangeByBookingRoomIdRp> GetHotelChangeByBookingRoomIdAsync(GetHotelChangeByBookingRoomIdRt pRt) {
            GetHotelChangeByBookingRoomIdRp _rtn = new GetHotelChangeByBookingRoomIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetHotelChangeByBookingRoomIdAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public ActionHotelChangeCheckInRp ActionHotelChangeCheckIn(ActionHotelChangeCheckInRt pRt) {
            ActionHotelChangeCheckInRp _rtn = new ActionHotelChangeCheckInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionHotelChangeCheckIn(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetChangeCheckInListByRoomBookingRIdRp GetChangeCheckInListByRoomBookingRId(GetChangeCheckInListByRoomBookingRIdRt pRt) {
            GetChangeCheckInListByRoomBookingRIdRp _rtn = new GetChangeCheckInListByRoomBookingRIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetChangeCheckInListByRoomBookingRId(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetHotelChangeCheckInListRp GetHotelChangeCheckInList(GetHotelChangeCheckInListRt pRt) {
            GetHotelChangeCheckInListRp _rtn = new GetHotelChangeCheckInListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetHotelChangeCheckInList(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetHotelChangeCheckInListRp> GetHotelChangeCheckInListAsync(GetHotelChangeCheckInListRt pRt) {
            GetHotelChangeCheckInListRp _rtn = new GetHotelChangeCheckInListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetHotelChangeCheckInListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion Hotel Change Check In

        #region Travel Agency Invoice

        public GetTravelInvoiceByBookingIdRp GetTravelInvoiceByBookingId(GetTravelInvoiceByBookingIdRt pRt) {
            GetTravelInvoiceByBookingIdRp _rtn = new GetTravelInvoiceByBookingIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTravelInvoiceByBookingId(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetTravelAgencyInvoiceRp SetTravelAgencyInvoice(SetTravelAgencyInvoiceRt pRt, ActionType pType) {
            SetTravelAgencyInvoiceRp _rtn = new SetTravelAgencyInvoiceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTravelAgencyInvoice(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion Travel Agency Invoice

        #region Client Info

        public SetPassengerDetailsRp SetPassengerDetails(SetPassengerDetailsRt SetPassengerDetailsRt, ActionType type) {
            SetPassengerDetailsRp _rtn = new SetPassengerDetailsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetPassengerDetails(SetPassengerDetailsRt, type);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion Client Info



        #region TourBooking

        public ActionBookingTourRp ActionBookingTour(ActionBookingTourRt pRt, ActionType pType) {
            ActionBookingTourRp _rtn = new ActionBookingTourRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionBookingTour(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBookingTourGuideLstRp> GetBookingTourGuideLstAsync(GetBookingTourGuideLstRt pRt) {
            GetBookingTourGuideLstRp _rtn = new GetBookingTourGuideLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingTourLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetBookingTourGuideLstRp GetBookingTourGuideLst(GetBookingTourGuideLstRt pRt) {
            GetBookingTourGuideLstRp _rtn = new GetBookingTourGuideLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingTourLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBookingTourGuideRp> GetBookingTourGuideAsync(GetBookingTourGuideRt pRt) {
            GetBookingTourGuideRp _rtn = new GetBookingTourGuideRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingTourAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetBookingTourGuideRp GetBookingTourGuide(GetBookingTourGuideRt pRt) {
            GetBookingTourGuideRp _rtn = new GetBookingTourGuideRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingTour(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion TourBooking

        #region PickUpBooking

        /// <summary>
        /// Action booking Pick Up.
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public ActionBookingPickUpRp ActionBookingPickUp(ActionBookingPickUpRt pRt, ActionType pType) {
            ActionBookingPickUpRp _rtn = new ActionBookingPickUpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionBookingPickUp(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Get booking Pick Up.
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public async Task<GetBookingPickUpRp> GetBookingPickUpAsync(GetBookingPickUpRt pRt) {
            GetBookingPickUpRp _rtn = new GetBookingPickUpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingPickUpAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Get booking Pick Up.
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetBookingPickUpRp GetBookingPickUp(GetBookingPickUpRt pRt) {
            GetBookingPickUpRp _rtn = new GetBookingPickUpRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingPickUp(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Get booking Pick Up List.
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public async Task<GetBookingPickUpLstRp> GetBookingPickUpLstAsync(GetBookingPickUpLstRt pRt) {
            GetBookingPickUpLstRp _rtn = new GetBookingPickUpLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingPickUpLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Get booking Pick Up List.
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public GetBookingPickUpLstRp GetBookingPickUpLst(GetBookingPickUpLstRt pRt) {
            GetBookingPickUpLstRp _rtn = new GetBookingPickUpLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingPickUpLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion PickUpBooking

        #region PersonTravelDoc

        public GetPersonTravelDocListRp GetPersonTravelDocList(GetPersonTravelDocListRt pRt) {
            GetPersonTravelDocListRp _rtn = new GetPersonTravelDocListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPersonTravelDocList(pRt);
                } catch (Exception _ex) {
                    throw;
                }
            }
            return _rtn;
        }

        public SetPersonTravelDocRp SetPersonTravelDoc(SetPersonTravelDocRt pRt, ActionType pType) {
            SetPersonTravelDocRp _rtn = new SetPersonTravelDocRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetPersonTravelDoc(pRt, pType);
                } catch (Exception _ex) {
                    throw;
                }
            }
            return _rtn;
        }

        #endregion PersonTravelDoc

        #region Air Ticket

        public GetPassengerDetailsByAirTicketNoRp GetPassengerDetailsByAirTicketNo(GetPassengerDetailsByAirTicketNoRt pRt) {
            GetPassengerDetailsByAirTicketNoRp _rtn = new GetPassengerDetailsByAirTicketNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPassengerDetailsByAirTicketNo(pRt);
                } catch {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAirTicketRouteLstRp GetAirTicketRouteLst(GetAirTicketRouteLstRt pGetAirTicketRoutesRt) {
            GetAirTicketRouteLstRp _rtn = new GetAirTicketRouteLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAirTicketRouteLst(pGetAirTicketRoutesRt);
                } catch {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetPassengerTravelDocsRp> GetPassengerTravelDocsAsync(GetPassengerTravelDocRt getPassengerTravelDocRt) {
            GetPassengerTravelDocsRp _rtn = new GetPassengerTravelDocsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPassengerTravelDocsAsync(getPassengerTravelDocRt);
                } catch {
                    throw;
                }
            }
            return _rtn;
        }

        public GetPassengerTravelDocsRp GetPassengerTravelDocs(GetPassengerTravelDocRt getPassengerTravelDocRt) {
            using (var _client = CreateClient()) {
                return _client.GetPassengerTravelDocs(getPassengerTravelDocRt);
            }
        }

        /// <summary>
        /// Get booking airticket
        /// </summary>
        /// <param name="getBookingAirTicketRt"></param>
        /// <returns></returns>
        public GetBookingAirTicketRp GetBookingAirTicket(GetBookingAirTicketRt getBookingAirTicketRt) {
            GetBookingAirTicketRp _rtn = new GetBookingAirTicketRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingAirTicket(getBookingAirTicketRt);
                } catch {
                    throw;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Get booking airticket async
        /// </summary>
        /// <param name="getBookingAirTicketRt"></param>
        /// <returns></returns>
        public async Task<GetBookingAirTicketRp> GetBookingAirTicketAsync(GetBookingAirTicketRt getBookingAirTicketRt) {
            GetBookingAirTicketRp _rtn = new GetBookingAirTicketRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingAirTicketAsync(getBookingAirTicketRt);
                } catch {
                    throw;
                }
            }
            return _rtn;
        }

        public GetBookingAirTicketLstRp GetBookingAirTicketLst(GetBookingAirTicketLstRt getBookingAirTicketRt) {
            using (var _client = CreateClient()) {
                return _client.GetBookingAirTicketLst(getBookingAirTicketRt);
            }
        }

        public ActionBookingAirTicketRp ActionBookingAirTicket(ActionBookingAirTicketRt pRt, ActionType pType) {
            ActionBookingAirTicketRp _rtn = new ActionBookingAirTicketRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionBookingAirTicket(pRt, pType);
                } catch {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAirTicketPassengerLstRp GetAirTicketPassengerLst(GetAirTicketPassengerLstRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetAirTicketPassengerLst(pRt);
            }
        }

        #endregion Air Ticket

        #region Passenger Details

        public ActionPassengerDetailsRp ActionPassengerDetails(ActionPassengerDetailsRt pRt, ActionType pType, long pBookingRid) {
            ActionPassengerDetailsRp _rtn = new ActionPassengerDetailsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionPassengerDetails(pRt, pType, pBookingRid);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetPassengerDuplicateValuesRp GetPassengerDuplicateValues(GetPassengerDuplicateValuesRt pRt) {
            GetPassengerDuplicateValuesRp _rtn = new GetPassengerDuplicateValuesRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPassengerDuplicateValues(pRt);
                } catch {
                    throw;
                }
            }
            return _rtn;
        }

        #endregion Passenger Details

        #region "Visa Repository"

        public GetBookingVisaRp GetBookingVisaResult(GetBookingVisaRt pRt) {
            GetBookingVisaRp _rtn = new GetBookingVisaRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingVisa(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBookingVisaRp> GetBookingVisaResultAsync(GetBookingVisaRt pRt) {
            GetBookingVisaRp _rtn = new GetBookingVisaRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingVisaAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBookingVisaLstRp> GetBookingVisaLstResultAsync(GetBookingVisaRt pRt) {
            GetBookingVisaLstRp _rtn = new GetBookingVisaLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingVisaLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetBookingVisaLstRp GetBookingVisaLstResult(GetBookingVisaRt pRt) {
            GetBookingVisaLstRp _rtn = new GetBookingVisaLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingVisaLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public ActionBookingVisaRp ActionBookingVisaListResult(ActionBookingVisaRt pActionBookingVisaRt, long bookingId, ActionType pActionType) {
            ActionBookingVisaRp _rtn = new ActionBookingVisaRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionBookingVisa(pActionBookingVisaRt, bookingId, pActionType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #region VisaCollection

        public async Task<GetVisaCollectionRp> GetVisaCollectionAsync(GetVisaCollectionRt GetVisaCollectionRt) {
            GetVisaCollectionRp _rtn = new GetVisaCollectionRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVisaCollectionAsync(GetVisaCollectionRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetVisaCollectionRp GetVisaCollection(GetVisaCollectionRt GetVisaCollectionRt) {
            GetVisaCollectionRp _rtn = new GetVisaCollectionRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetVisaCollection(GetVisaCollectionRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetVisaCollectionRp SetVisaCollection(SetVisaCollectionRt pRt, ActionType pType) {
            SetVisaCollectionRp _rtn = new SetVisaCollectionRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetVisaCollection(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion VisaCollection

        #endregion "Visa Repository"

        #region "CheckInServiceRepository"

        public ActionCheckInServiceRp ActionCheckInService(ActionCheckInServiceRt pRt, ActionType pType) {
            ActionCheckInServiceRp _rtn = new ActionCheckInServiceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionCheckInService(pRt, pType, 0);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCheckInServiceRp GetCheckinServiceAirTicket(GetCheckInServiceRt pRt) {
            GetCheckInServiceRp _rtn = new GetCheckInServiceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCheckInService(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCheckInServiceRp> GetCheckinServiceAirTicketAsync(GetCheckInServiceRt pRt) {
            GetCheckInServiceRp _rtn = new GetCheckInServiceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCheckInServiceAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCheckInServiceLstRp> GetCheckInServiceLstAsync(GetCheckInServiceRt pRt) {
            GetCheckInServiceLstRp _rtn = new GetCheckInServiceLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCheckInServiceLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #region CheckInServicePassengerInfo

        public async Task<GetCheckInPassengerDetailListRp> GetCheckInPassengerDetailListAsync(GetCheckInPassengerDetailListRt GetCheckInPassengerDetailListRt) {
            GetCheckInPassengerDetailListRp _rtn = new GetCheckInPassengerDetailListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCheckInPassengerDetailListAsync(GetCheckInPassengerDetailListRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCheckInPassengerDetailListRp GetCheckInPassengerDetailList(GetCheckInPassengerDetailListRt GetCheckInPassengerDetailListRt) {
            GetCheckInPassengerDetailListRp _rtn = new GetCheckInPassengerDetailListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCheckInPassengerDetailList(GetCheckInPassengerDetailListRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion CheckInServicePassengerInfo

        #endregion "CheckInServiceRepository"

        #region "FerryRepository"

        public async Task<GetAllotmentsofFerryRecordRp> GetAllotmentsofFerryRecordAsync(GetAllotmentsofFerryRecordRt GetAllotmentsofFerryRecordRt) {
            GetAllotmentsofFerryRecordRp _rtn = new GetAllotmentsofFerryRecordRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAllotmentsofFerryRecordAsync(GetAllotmentsofFerryRecordRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetAllotmentsofFerryRecordRp SetAllotmentsofFerryRecord(SetAllotmentsofFerryRecordRt pRt, ActionType pType) {
            SetAllotmentsofFerryRecordRp _rtn = new SetAllotmentsofFerryRecordRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAllotmentsofFerryRecord(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #region BookingFerry

        /// <summary>
        /// Get booking ferry detail.
        /// </summary>
        /// <param name="pGetBookingFerryRt"></param>
        /// <returns></returns>
        public async Task<GetBookingFerryRp> GetBookingFerryAsync(GetBookingFerryRt pGetBookingFerryRt) {
            GetBookingFerryRp _rtn = new GetBookingFerryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingFerryAsync(pGetBookingFerryRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Get booking ferry list.
        /// </summary>
        /// <param name="pGetBookingFerryRt"></param>
        /// <returns></returns>
        public GetBookingFerryLstRp GetBookingFerryLst(GetBookingFerryRt pGetBookingFerryRt) {
            using (var _client = CreateClient()) {
                return _client.GetBookingFerryLst(pGetBookingFerryRt);
            }
        }

        public async Task<GetBookingFerryLstRp> GetBookingFerryLstAsync(GetBookingFerryRt pGetBookingFerryRt) {
            GetBookingFerryLstRp _rtn = new GetBookingFerryLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingFerryLstAsync(pGetBookingFerryRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        /// <summary>
        /// Get booking Ferry Ticket Allotment List.
        /// </summary>
        /// <param name="pGetBookingFerryTicketsAllotmentLstRt"></param>
        /// <returns></returns>
        public async Task<GetBookingFerryTicketsAllotmentLstRp> GetBookingFerryTicketsAllotmentLstAsync(GetBookingFerryTicketsAllotmentLstRt pGetBookingFerryTicketsAllotmentLstRt) {
            GetBookingFerryTicketsAllotmentLstRp _rtn = new GetBookingFerryTicketsAllotmentLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingFerryTicketsAllotmentLstAsync(pGetBookingFerryTicketsAllotmentLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Get booking ferry detail.
        /// </summary>
        /// <param name="pGetBookingFerryRt"></param>
        /// <returns></returns>
        public GetBookingFerryRp GetBookingFerry(GetBookingFerryRt pGetBookingFerryRt) {
            GetBookingFerryRp _rtn = new GetBookingFerryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingFerry(pGetBookingFerryRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public ActionBookingFerryRp ActionBookingFerry(ActionBookingFerryRt pRt, ActionType pType) {
            ActionBookingFerryRp _rtn = new ActionBookingFerryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionBookingFerry(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public long? GetMaxRecieptNoFerry() {
            long? result;
            using (var _client = CreateClient()) {
                try {
                    result = _client.GetMaxRecieptNoFerry();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return result;
        }

        #endregion BookingFerry

        #region AllotmentTicket

        public async Task<GetAllotmentTicketRp> GetAllotmentTicketAsync(GetAllotmentTicketRt GetAllotmentTicketRt) {
            GetAllotmentTicketRp _rtn = new GetAllotmentTicketRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAllotmentTicketAsync(GetAllotmentTicketRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAllotmentTicketRp GetAllotmentTicket(GetAllotmentTicketRt GetAllotmentTicketRt) {
            GetAllotmentTicketRp _rtn = new GetAllotmentTicketRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAllotmentTicket(GetAllotmentTicketRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetAllotmentTicketRp SetAllotmentTicket(SetAllotmentTicketRt pRt, ActionType pType) {
            SetAllotmentTicketRp _rtn = new SetAllotmentTicketRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAllotmentTicket(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion AllotmentTicket

        #region Booking

        public async Task<GetBookingRp> GetBookingAsync(GetBookingRt GetBookingRt) {
            GetBookingRp _rtn = new GetBookingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingAsync(GetBookingRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetBookingRp GetBooking(GetBookingRt GetBookingRt) {
            GetBookingRp _rtn = new GetBookingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBooking(GetBookingRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetBookingRp SetBooking(SetBookingRt pRt, ActionType pType) {
            SetBookingRp _rtn = new SetBookingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetBooking(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion Booking

        #region eVoucher

        public async Task<GeteVoucherRp> GeteVoucherAsync(GeteVoucherRt GeteVoucherRt) {
            GeteVoucherRp _rtn = new GeteVoucherRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GeteVoucherAsync(GeteVoucherRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GeteVoucherRp GeteVoucher(GeteVoucherRt GeteVoucherRt) {
            GeteVoucherRp _rtn = new GeteVoucherRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GeteVoucher(GeteVoucherRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SeteVoucherRp SeteVoucher(SeteVoucherRt pRt, ActionType pType) {
            SeteVoucherRp _rtn = new SeteVoucherRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SeteVoucher(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion eVoucher

        #region TicketCollection

        public async Task<GetTicketCollectionRp> GetTicketCollectionAsync(GetTicketCollectionRt GetTicketCollectionRt) {
            GetTicketCollectionRp _rtn = new GetTicketCollectionRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTicketCollectionAsync(GetTicketCollectionRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTicketCollectionRp GetTicketCollection(GetTicketCollectionRt GetTicketCollectionRt) {
            GetTicketCollectionRp _rtn = new GetTicketCollectionRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTicketCollection(GetTicketCollectionRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion TicketCollection

        #region TicketPricing

        public GetTicketPricingRp GetTicketPricing(GetTicketPricingRt GetTicketPricingRt) {
            GetTicketPricingRp _rtn = new GetTicketPricingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTicketPricing(GetTicketPricingRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTicketPricingRp> GetTicketPricingAsync(GetTicketPricingRt GetTicketPricingRt) {
            GetTicketPricingRp _rtn = new GetTicketPricingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTicketPricingAsync(GetTicketPricingRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetTicketPricingRp SetTicketPricing(SetTicketPricingRt pRt, ActionType pType) {
            SetTicketPricingRp _rtn = new SetTicketPricingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTicketPricing(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetUnitPriceAndCostByRowIdRp SetUnitPriceAndCostByRowId(SetUnitPriceAndCostByRowIdRt pRt, ActionType pType) {
            SetUnitPriceAndCostByRowIdRp _rtn = new SetUnitPriceAndCostByRowIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetUnitPriceAndCostByRowId(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetUnitPriceAndCostByRowIdRp> SetUnitPriceAndCostByRowIdAsync(SetUnitPriceAndCostByRowIdRt pRt, ActionType pType) {
            SetUnitPriceAndCostByRowIdRp _rtn = new SetUnitPriceAndCostByRowIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetUnitPriceAndCostByRowIdAsync(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion TicketPricing

        #region GetUpdateFerryHelicopterTicketsCost

        public async Task<GetUpdateFerryHelicopterTicketsCostRp> GetUpdateFerryHelicopterTicketsCostAsync(GetUpdateFerryHelicopterTicketsCostRt GetUpdateFerryHelicopterTicketsCostRt) {
            GetUpdateFerryHelicopterTicketsCostRp _rtn = new GetUpdateFerryHelicopterTicketsCostRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUpdateFerryHelicopterTicketsCostAsync(GetUpdateFerryHelicopterTicketsCostRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetUpdateFerryHelicopterTicketsCostRp GetUpdateFerryHelicopterTicketsCost(GetUpdateFerryHelicopterTicketsCostRt GetUpdateFerryHelicopterTicketsCostRt) {
            GetUpdateFerryHelicopterTicketsCostRp _rtn = new GetUpdateFerryHelicopterTicketsCostRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUpdateFerryHelicopterTicketsCost(GetUpdateFerryHelicopterTicketsCostRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetUpdateFerryHelicopterTicketsCostRp SetUpdateFerryHelicopterTicketsCost(SetUpdateFerryHelicopterTicketsCostRt pRt, ActionType pType) {
            SetUpdateFerryHelicopterTicketsCostRp _rtn = new SetUpdateFerryHelicopterTicketsCostRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetUpdateFerryHelicopterTicketsCost(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion GetUpdateFerryHelicopterTicketsCost

        #region RouteWithAvailbleTickets

        public async Task<GetRouteWithAvailbleTicketsRp> GetRouteWithAvailbleTicketsAsync(GetRouteWithAvailbleTicketsRt GetRouteWithAvailbleTicketsRt) {
            GetRouteWithAvailbleTicketsRp _rtn = new GetRouteWithAvailbleTicketsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRouteWithAvailbleTicketsAsync(GetRouteWithAvailbleTicketsRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion RouteWithAvailbleTickets

        #region BookingHeli

        public async Task<GetBookingHeliRp> GetBookingHeliAsync(GetBookingHeliRt GetBookingHeliRt) {
            GetBookingHeliRp _rtn = new GetBookingHeliRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingHeliAsync(GetBookingHeliRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Get List Of Helicopters
        /// </summary>
        /// <param name="GetBookingHeliRt"></param>
        /// <returns>Task<GetBookingHeliLstRp></returns>
        public async Task<GetBookingHeliLstRp> GetBookingHeliLstAsync(GetBookingHeliRt pGetBookingHeliRt) {
            GetBookingHeliLstRp _rtn = new GetBookingHeliLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingHeliLstAsync(pGetBookingHeliRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetBookingHeliRp GetBookingHeli(GetBookingHeliRt GetBookingHeliRt) {
            GetBookingHeliRp _rtn = new GetBookingHeliRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingHeli(GetBookingHeliRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public ActionBookingHeliRp ActionBookingHeli(ActionBookingHeliRt pRt, long? pBookingId, ActionType pType) {
            ActionBookingHeliRp _rtn = new ActionBookingHeliRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionBookingHeli(pRt, ref pBookingId, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPriceCostAndHandlingFeeRp> GetPriceCostAndHandlingFee(GetPriceCostAndHandlingFeeRt GetPriceCostAndHandlingFeeRt) {
            GetPriceCostAndHandlingFeeRp _rtn = new GetPriceCostAndHandlingFeeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPriceCostAndHandlingFeeAsync(GetPriceCostAndHandlingFeeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion BookingHeli

        #endregion "FerryRepository"

        #region "HotelRepository"

        #region GetHotelBookingRequestDtl

        public async Task<GetHotelBookingRequestRp> GetHotelBookingRequestDtlAsync(GetHotelBookingRequestDtlRt getHotelBookingRequestDtlRt) {
            GetHotelBookingRequestRp _rtn = new GetHotelBookingRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetHotelBookingRequestDtlAsync(getHotelBookingRequestDtlRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetHotelBookingRequestRp GetHotelBookingRequestDtl(GetHotelBookingRequestDtlRt getHotelBookingRequestDtlRt) {
            GetHotelBookingRequestRp _rtn = new GetHotelBookingRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetHotelBookingRequestDtl(getHotelBookingRequestDtlRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetServiceCoutnerListByHotelRp> GetServiceCoutnerListByHotelAsync(GetServiceCoutnerListByHotelRt getServiceCoutnerListByHotelRt) {
            GetServiceCoutnerListByHotelRp _rtn = new GetServiceCoutnerListByHotelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetServiceCoutnerListByHotelAsync(getServiceCoutnerListByHotelRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetServiceCoutnerListByHotelRp GetServiceCoutnerListByHotel(GetServiceCoutnerListByHotelRt getServiceCoutnerListByHotelRt) {
            GetServiceCoutnerListByHotelRp _rtn = new GetServiceCoutnerListByHotelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetServiceCoutnerListByHotel(getServiceCoutnerListByHotelRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion GetHotelBookingRequestDtl

        #region ActionHotelBookingRequest

        public ActionHotelBookingRequestRp ActionHotelBookingRequest(ActionHotelBookingRequestRt pRt, ActionType pType) {
            ActionHotelBookingRequestRp _rtn = new ActionHotelBookingRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionHotelBookingRequest(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion ActionHotelBookingRequest

        #region ActionRoomBookingDetails

        public ActionRoomBookingDetailsRp ActionRoomBookingDetails(ActionRoomBookingDetailsRt pRt, ActionType pType) {
            ActionRoomBookingDetailsRp _rtn = new ActionRoomBookingDetailsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionRoomBookingDetails(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<ActionRoomBookingDetailsRp> ActionRoomBookingDetailsAsync(ActionRoomBookingDetailsRt pRt, ActionType type) {
            var reponse = new ActionRoomBookingDetailsRp();
            using (var client = CreateClient()) {
                reponse = await client.ActionRoomBookingDetailsAsync(pRt, type);
            }
            return reponse;
        }

        #endregion ActionRoomBookingDetails

        #region Hotel And Room Allotment Daily Record

        public async Task<GetRoomAllotmentDailyRecordRp> GetRoomAllotmentDailyRecordAsync(GetRoomAllotmentDailyRecordRt getRoomAllotmentDailyRecordRt) {
            GetRoomAllotmentDailyRecordRp _rtn = new GetRoomAllotmentDailyRecordRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRoomAllotmentDailyRecordAsync(getRoomAllotmentDailyRecordRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRoomAllotmentDailyRecordRp GetRoomAllotmentDailyRecord(GetRoomAllotmentDailyRecordRt getRoomAllotmentDailyRecordRt) {
            GetRoomAllotmentDailyRecordRp _rtn = new GetRoomAllotmentDailyRecordRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRoomAllotmentDailyRecord(getRoomAllotmentDailyRecordRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetRoomAllotmentDailyRecordRp SetRoomAllotmentDailyRecord(SetRoomAllotmentDailyRecordRt pRt, ActionType pType) {
            SetRoomAllotmentDailyRecordRp _rtn = new SetRoomAllotmentDailyRecordRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetRoomAllotmentDailyRecord(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetHotelAllotmentDailyRecordRp> GetHotelAllotmentDailyRecordAsync(GetHotelAllotmentDailyRecordRt getHotelAllotmentDailyRecordRt) {
            GetHotelAllotmentDailyRecordRp _rtn = new GetHotelAllotmentDailyRecordRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetHotelAllotmentDailyRecordAsync(getHotelAllotmentDailyRecordRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetHotelAllotmentDailyRecordRp GetHotelAllotmentDailyRecord(GetHotelAllotmentDailyRecordRt getHotelAllotmentDailyRecordRt) {
            GetHotelAllotmentDailyRecordRp _rtn = new GetHotelAllotmentDailyRecordRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetHotelAllotmentDailyRecord(getHotelAllotmentDailyRecordRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion Hotel And Room Allotment Daily Record

        #region Hotel Request

        public async Task<GetHotelRequestDtlRp> GetHotelRequestDtlAsync(GetHotelRequestDtlRt getHotelRequestDtlRt) {
            GetHotelRequestDtlRp _rtn = new GetHotelRequestDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetHotelRequestDtlAsync(getHotelRequestDtlRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetHotelRequestDtlRp GetHotelRequestDtl(GetHotelRequestDtlRt getHotelRequestDtlRt) {
            GetHotelRequestDtlRp _rtn = new GetHotelRequestDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetHotelRequestDtl(getHotelRequestDtlRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetHotelRequestDtlLstRp GetHotelRequestDtlLst(GetHotelRequestDtlLstRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetHotelRequestDtlLst(pRt);
            }
        }

        public GetHotelRequestPriorityHotelsRp GetHotelRequestPriorityHotels(GetHotelRequestPriorityHotelsRt getHotelRequestRt) {
            GetHotelRequestPriorityHotelsRp _rtn = new GetHotelRequestPriorityHotelsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetHotelRequestPriorityHotels(getHotelRequestRt);
                } catch {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetHotelRequestPriorityHotelsRp> GetHotelRequestPriorityHotelsAsync(GetHotelRequestPriorityHotelsRt getHotelRequestRt) {
            GetHotelRequestPriorityHotelsRp _rtn = new GetHotelRequestPriorityHotelsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetHotelRequestPriorityHotelsAsync(getHotelRequestRt);
                } catch {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetLockServiceCounterForHotelRequestRp> GetLockServiceCounterForHotelRequestAsync(GetLockServiceCounterForHotelRequestRt GetLockServiceCounterForHotelRequestRt) {
            GetLockServiceCounterForHotelRequestRp _rtn = new GetLockServiceCounterForHotelRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetLockServiceCounterForHotelRequestAsync(GetLockServiceCounterForHotelRequestRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetLockServiceCounterForHotelRequestRp GetLockServiceCounterForHotelRequest(GetLockServiceCounterForHotelRequestRt getLockServiceCounterForHotelRequestRt) {
            GetLockServiceCounterForHotelRequestRp _rtn = new GetLockServiceCounterForHotelRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetLockServiceCounterForHotelRequest(getLockServiceCounterForHotelRequestRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetLockServiceCounterForHotelRequestRp SetLockServiceCounterForHotelRequest(SetLockServiceCounterForHotelRequestRt pRt, ActionType pType) {
            SetLockServiceCounterForHotelRequestRp _rtn = new SetLockServiceCounterForHotelRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetLockServiceCounterForHotelRequest(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetHotelRequestDtlRp SetHotelRequestDtl(SetHotelRequestDtlRt pRt, ActionType pType) {
            SetHotelRequestDtlRp _rtn = new SetHotelRequestDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetHotelRequestDtl(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public ActionBookingHotelRp ActionBookingHotel(ActionBookingHotelRt pRt, ActionType pType) {
            ActionBookingHotelRp _rtn = new ActionBookingHotelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionBookingHotel(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBookingHotelRp> GetBookingHotelAsync(GetBookingHotelRt getBookingHotelRt) {
            GetBookingHotelRp _rtn = new GetBookingHotelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingHotelAsync(getBookingHotelRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Get booking hotel list
        /// </summary>
        /// <param name="getBookingHotelRt"></param>
        /// <returns></returns>
        public async Task<GetBookingHotelLstRp> GetBookingHotelLstAsync(GetBookingHotelLstRt getBookingHotelRt) {
            GetBookingHotelLstRp _rtn = new GetBookingHotelLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingHotelLstAsync(getBookingHotelRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Get booking hotel
        /// </summary>
        /// <param name="getBookingHotel"></param>
        /// <returns></returns>
        public GetBookingHotelRp GetBookingHotel(GetBookingHotelRt getBookingHotel) {
            GetBookingHotelRp _rtn = new GetBookingHotelRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingHotel(getBookingHotel);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion Hotel Request

        #region RoomBookingDetails

        public async Task<GetRoomBookingDetailsRp> GetRoomBookingDetailsAsync(GetRoomBookingDetailsRt GetRoomBookingDetailsRt) {
            GetRoomBookingDetailsRp _rtn = new GetRoomBookingDetailsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRoomBookingDetailsAsync(GetRoomBookingDetailsRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRoomBookingDetailsRp GetRoomBookingDetails(GetRoomBookingDetailsRt GetRoomBookingDetailsRt) {
            GetRoomBookingDetailsRp _rtn = new GetRoomBookingDetailsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRoomBookingDetails(GetRoomBookingDetailsRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRoomPricingDetailsByRoomIdAllotmentIdRp GetRoomPricingDetailsByRoomIdAllotmentId(GetRoomPricingDetailsByRoomIdAllotmentIdRt prt) {
            GetRoomPricingDetailsByRoomIdAllotmentIdRp _rtn = new GetRoomPricingDetailsByRoomIdAllotmentIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRoomPricingDetailsByRoomIdAllotmentId(prt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetHotelDailyCheckInRecordByRoombookingIdRp GetHotelDailyCheckInRecordByRoombookingId(GetHotelDailyCheckInRecordByRoombookingIdRt prt) {
            GetHotelDailyCheckInRecordByRoombookingIdRp _rtn = new GetHotelDailyCheckInRecordByRoombookingIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetHotelDailyCheckInRecordByRoombookingId(prt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetHotelListRp GetHotelList(GetHotelListRt prt) {
            GetHotelListRp _rtn = new GetHotelListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetHotelList(prt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetRoomBookingLstRp> GetRoomBookingLstAsync(GetRoomBookingLstRt GetRoomBookingLstRt) {
            GetRoomBookingLstRp _rtn = new GetRoomBookingLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRoomBookingLstAsync(GetRoomBookingLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRoomBookingLstRp GetRoomBookingLst(GetRoomBookingLstRt GetRoomBookingLstRt) {
            GetRoomBookingLstRp _rtn = new GetRoomBookingLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRoomBookingLst(GetRoomBookingLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetRoomBookingLstByHotelRidRp GetRoomBookingLstByHotelRid(GetRoomBookingLstByHotelRidRt GetRoomBookingLstByHotelRidRt) {
            GetRoomBookingLstByHotelRidRp _rtn = new GetRoomBookingLstByHotelRidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRoomBookingLstByHotelRid(GetRoomBookingLstByHotelRidRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion RoomBookingDetails

        public GetAssignedRoomBookingDetailsRp GetAssignedRoomBookingDetails(GetAssignedRoomBookingDetailsRt getAssignedRoomBookingDetails) {
            GetAssignedRoomBookingDetailsRp _rtn = new GetAssignedRoomBookingDetailsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAssignedRoomBookingDetails(getAssignedRoomBookingDetails);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAssignedHotelBookingDetailsRp GetAssignedHotelBookingDetails(GetAssignedHotelBookingDetailsRt getAssignedHotelBookingDetails) {
            GetAssignedHotelBookingDetailsRp _rtn = new GetAssignedHotelBookingDetailsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAssignedHotelBookingDetails(getAssignedHotelBookingDetails);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAssignedHotelBookingDetailsRp> GetAssignedHotelBookingDetailsAsync(GetAssignedHotelBookingDetailsRt getAssignedHotelBookingDetails) {
            GetAssignedHotelBookingDetailsRp _rtn = new GetAssignedHotelBookingDetailsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAssignedHotelBookingDetailsAsync(getAssignedHotelBookingDetails);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetHotelRequestRp SetHotelRequest(SetHotelRequestRt pRt, ActionType pType) {
            SetHotelRequestRp _rtn = new SetHotelRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetHotelRequest(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetHotelBookingsByRequestRidRp GetHotelBookingsByRequestRid(GetHotelBookingsByRequestRidRt pGetHotelBookingsByRequestRidRt) {
            GetHotelBookingsByRequestRidRp _rtn = new GetHotelBookingsByRequestRidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetHotelBookingsByRequestRid(pGetHotelBookingsByRequestRidRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBookingHotelByBookingRidRp> GetBookingHotelByBookingRidAsync(GetBookingHotelByBookingRidRt pRt) {
            var response = new GetBookingHotelByBookingRidRp();
            using (var client = CreateClient()) {
                try {
                    response = await client.GetBookingHotelByBookingRidAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return response;
        }

        public void CheckRoomKeyPasscode(ref string pKeyPasscode) {
            using (var client = CreateClient()) {
                try {
                    client.CheckRoomKeyPasscode(ref pKeyPasscode);
                } catch (Exception ex) {
                    throw ex;
                }
            }
        }

        #endregion "HotelRepository"

        #region "PrivatePlaneRepository"

        /// <summary>
        /// Get private plane detail async.
        /// </summary>
        /// <param name="pGetBookingPrivatePlaneRt"></param>
        /// <returns></returns>
        public async Task<GetBookingPrivatePlaneRp> GetBookingPrivatePlaneAsync(GetBookingPrivatePlaneRt pGetBookingPrivatePlaneRt) {
            GetBookingPrivatePlaneRp _rtn = new GetBookingPrivatePlaneRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingPrivatePlaneAsync(pGetBookingPrivatePlaneRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Get private plane detail.
        /// </summary>
        /// <param name="pGetBookingPrivatePlaneRt"></param>
        /// <returns></returns>
        public GetBookingPrivatePlaneRp GetBookingPrivatePlane(GetBookingPrivatePlaneRt pGetBookingPrivatePlaneRt) {
            GetBookingPrivatePlaneRp _rtn = new GetBookingPrivatePlaneRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingPrivatePlane(pGetBookingPrivatePlaneRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        /// <summary>
        /// Get private plane list.
        /// </summary>
        /// <param name="pGetBookingPrivatePlaneRt"></param>
        /// <returns></returns>
        public async Task<GetBookingPrivatePlaneLstRp> GetBookingPrivatePlaneLstAsync(GetBookingPrivatePlaneRt pGetBookingPrivatePlaneRt) {
            GetBookingPrivatePlaneLstRp _rtn = new GetBookingPrivatePlaneLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingPrivatePlaneLstAsync(pGetBookingPrivatePlaneRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBookingPrivatePlaneByBookingRIdRp> GetBookingPrivatePlaneByBookingRId(GetBookingPrivatePlaneByBookingRIdRt GetBookingPrivatePlaneByBookingRIdRt) {
            GetBookingPrivatePlaneByBookingRIdRp _rtn = new GetBookingPrivatePlaneByBookingRIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingPrivatePlaneByBookingRIdAsync(GetBookingPrivatePlaneByBookingRIdRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public ActionBookingPrivatePlaneRp ActionBookingPrivatePlane(ActionBookingPrivatePlaneRt pRt, long pBookingId, ActionType pType) {
            ActionBookingPrivatePlaneRp _rtn = new ActionBookingPrivatePlaneRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionBookingPrivatePlane(pRt, pBookingId, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPrivatePlaneRouteDtlLstRp GetPrivatePlaneRouteDtlLst(GetPrivatePlaneRouteDtlLstRt pRt) {
            GetPrivatePlaneRouteDtlLstRp _rtn = new GetPrivatePlaneRouteDtlLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPrivatePlaneRouteDtlLst(pRt);
                } catch {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetPrivatePlaneRouteDtlLstRp> GetPrivatePlaneRouteDtlLstAsync(GetPrivatePlaneRouteDtlLstRt pRt) {
            GetPrivatePlaneRouteDtlLstRp _rtn = new GetPrivatePlaneRouteDtlLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPrivatePlaneRouteDtlLstAsync(pRt);
                } catch {
                    throw;
                }
            }
            return _rtn;
        }

        #endregion "PrivatePlaneRepository"

        #region "RestaurantRepository"

        public GetBookingRestaurantRp GetBookingRestaurant(GetBookingRestaurantRt pGetBookingRestaurantRt) {
            GetBookingRestaurantRp _rtn = new GetBookingRestaurantRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingRestaurant(pGetBookingRestaurantRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBookingRestaurantRp> GetBookingRestaurantAsync(GetBookingRestaurantRt pGetBookingRestaurantRt) {
            GetBookingRestaurantRp _rtn = new GetBookingRestaurantRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingRestaurantAsync(pGetBookingRestaurantRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBookingRestaurantLstRp> GetBookingRestaurantLstAsync(GetBookingRestaurantRt pGetBookingRestaurantRt) {
            GetBookingRestaurantLstRp _rtn = new GetBookingRestaurantLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingRestaurantLstAsync(pGetBookingRestaurantRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public ActionBookingRestaurantRp ActionBookingRestaurant(ActionBookingRestaurantRt pRt, long pBookingId, ActionType pType) {
            ActionBookingRestaurantRp _rtn = new ActionBookingRestaurantRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionBookingRestaurant(pRt, pBookingId, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public ActionBookingRestaurantRp ActionBookingRestaurant(ActionBookingRestaurantRt pSetBookingRestaurantRt, ActionType pType) {
            ActionBookingRestaurantRp _rtn = new ActionBookingRestaurantRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionBookingRestaurant(pSetBookingRestaurantRt, 1, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion "RestaurantRepository"

        #region "TravelPackageRepository"

        #region Booking Travel Package

        public async Task<GetBookingTravelPackageRp> GetBookingTravelPackageAsync(GetBookingTravelPackageRt getBookingTravelPackageRt) {
            GetBookingTravelPackageRp _rtn = new GetBookingTravelPackageRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingTravelPackageAsync(getBookingTravelPackageRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBookingTravelPackageLstRp> GetBookingTravelPackageLstAsync(GetBookingTravelPackageRt getBookingTravelPackageRt) {
            GetBookingTravelPackageLstRp _rtn = new GetBookingTravelPackageLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingTravelPackageLstAsync(getBookingTravelPackageRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetBookingTravelPackageLstRp GetBookingTravelPackageLst(GetBookingTravelPackageRt getBookingTravelPackageRt) {
            GetBookingTravelPackageLstRp _rtn = new GetBookingTravelPackageLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingTravelPackageLst(getBookingTravelPackageRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetBookingTravelPackageRp GetBookingTravelPackage(GetBookingTravelPackageRt pRt) {
            GetBookingTravelPackageRp _rtn = new GetBookingTravelPackageRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingTravelPackage(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetFerryDetailsByPackageIdRp> GetFerryDetailsByPackageIdAsync(GetFerryDetailsByPackageIdRt getFerryDetailsByPackageIdRt) {
            GetFerryDetailsByPackageIdRp _rtn = new GetFerryDetailsByPackageIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetFerryDetailsByPackageIdAsync(getFerryDetailsByPackageIdRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetFerryDetailsByPackageIdRp GetFerryDetailsByPackageId(GetFerryDetailsByPackageIdRt pRt) {
            GetFerryDetailsByPackageIdRp _rtn = new GetFerryDetailsByPackageIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetFerryDetailsByPackageId(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetHeliDetailsByPackageIdRp> GetHeliDetailsByPackageIdAsync(GetHeliDetailsByPackageIdRt getHeliDetailsByPackageIdRt) {
            GetHeliDetailsByPackageIdRp _rtn = new GetHeliDetailsByPackageIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetHeliDetailsByPackageIdAsync(getHeliDetailsByPackageIdRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetHeliDetailsByPackageIdRp GetHeliDetailsByPackageId(GetHeliDetailsByPackageIdRt pRt) {
            GetHeliDetailsByPackageIdRp _rtn = new GetHeliDetailsByPackageIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetHeliDetailsByPackageId(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBookingTourDetailsByPackageIdRp> GetBookingTourDetailsByPackageIdAsync(GetBookingTourDetailsByPackageIdRt getBookingTourDetailsByPackageIdRt) {
            GetBookingTourDetailsByPackageIdRp _rtn = new GetBookingTourDetailsByPackageIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingTourDetailsByPackageIdAsync(getBookingTourDetailsByPackageIdRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetBookingTourDetailsByPackageIdRp GetBookingTourDetailsByPackageId(GetBookingTourDetailsByPackageIdRt pRt) {
            GetBookingTourDetailsByPackageIdRp _rtn = new GetBookingTourDetailsByPackageIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingTourDetailsByPackageId(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAirTicketDetailsByPackageIdRp> GetAirTicketDetailsByPackageIdAsync(GetAirTicketDetailsByPackageIdRt getAirTicketDetailsByPackageIdRt) {
            GetAirTicketDetailsByPackageIdRp _rtn = new GetAirTicketDetailsByPackageIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAirTicketDetailsByPackageIdAsync(getAirTicketDetailsByPackageIdRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAirTicketDetailsByPackageIdRp GetAirTicketDetailsByPackageId(GetAirTicketDetailsByPackageIdRt pRt) {
            GetAirTicketDetailsByPackageIdRp _rtn = new GetAirTicketDetailsByPackageIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAirTicketDetailsByPackageId(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAddExpDetailsByPackageIdRp> GetAddExpDetailsByPackageIdAsync(GetAddExpDetailsByPackageIdRt getAddExpDetailsByPackageIdRt) {
            GetAddExpDetailsByPackageIdRp _rtn = new GetAddExpDetailsByPackageIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAddExpDetailsByPackageIdAsync(getAddExpDetailsByPackageIdRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAddExpDetailsByPackageIdRp GetAddExpDetailsByPackageId(GetAddExpDetailsByPackageIdRt pRt) {
            GetAddExpDetailsByPackageIdRp _rtn = new GetAddExpDetailsByPackageIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAddExpDetailsByPackageId(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetShowTicketBookingDetailsByPkgIdRp> GetShowTicketBookingDetailsByPkgIdAsync(GetShowTicketBookingDetailsByPkgIdRt getShowTicketBookingDetailsByPkgIdRt) {
            GetShowTicketBookingDetailsByPkgIdRp _rtn = new GetShowTicketBookingDetailsByPkgIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetShowTicketBookingDetailsByPkgIdAsync(getShowTicketBookingDetailsByPkgIdRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetShowTicketBookingDetailsByPkgIdRp GetShowTicketBookingDetailsByPkgId(GetShowTicketBookingDetailsByPkgIdRt pRt) {
            GetShowTicketBookingDetailsByPkgIdRp _rtn = new GetShowTicketBookingDetailsByPkgIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetShowTicketBookingDetailsByPkgId(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetHotelBookingRequestDetailsByPkgIdRp> GetHotelBookingRequestDetailsByPkgIdAsync(GetHotelBookingRequestDetailsByPkgIdRt getHotelBookingRequestDetailsByPkgIdRt) {
            GetHotelBookingRequestDetailsByPkgIdRp _rtn = new GetHotelBookingRequestDetailsByPkgIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetHotelBookingRequestDetailsByPkgIdAsync(getHotelBookingRequestDetailsByPkgIdRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetHotelBookingRequestDetailsByPkgIdRp GetHotelBookingRequestDetailsByPkgId(GetHotelBookingRequestDetailsByPkgIdRt pRt) {
            GetHotelBookingRequestDetailsByPkgIdRp _rtn = new GetHotelBookingRequestDetailsByPkgIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetHotelBookingRequestDetailsByPkgId(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion Booking Travel Package

        #region Action Travel Package

        public ActionBookingTravelPackageRp ActionBookingTravelPackage(ActionBookingTravelPackageRt pRt, ActionType pType) {
            ActionBookingTravelPackageRp _rtn = new ActionBookingTravelPackageRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionBookingTravelPackage(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion Action Travel Package

        #endregion "TravelPackageRepository"

        #region AirTicket Details By Order No

        public GetAirTicketDetailsByOrderNoRp GetAirticketDetailsByOrderNo(GetAirTicketDetailsByOrderNoRt pRt) {
            GetAirTicketDetailsByOrderNoRp _rtn = new GetAirTicketDetailsByOrderNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAirticketDetailsByOrderNo(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion AirTicket Details By Order No

        public GetPassengerDetailsByBookingIdRp GetPassengerDetailsId(GetPassengerDetailsByBookingIdRt pRt) {
            var response = new GetPassengerDetailsByBookingIdRp();
            using (var client = CreateClient()) {
                response = client.GetPassengerDetailsId(pRt);
            }

            return response;
        }

        public async Task<GetPassengerDetailsByBookingIdRp> GetPassengerDetailsIdAsync(GetPassengerDetailsByBookingIdRt pRt) {
            var response = new GetPassengerDetailsByBookingIdRp();
            using (var client = CreateClient()) {
                response = await client.GetPassengerDetailsIdAsync(pRt);
            }

            return response;
        }

        public GetRestaurantSettingsRp GetRestaurantSetting(GetRestaurantSettingsRt pRt) {
            var response = new GetRestaurantSettingsRp();
            using (var client = CreateClient()) {
                response = client.GetRestaurantSetting(pRt);
            }

            return response;
        }

        public async Task<GetRestaurantSettingsRp> GetRestaurantSettingAsync(GetRestaurantSettingsRt pRt) {
            var response = new GetRestaurantSettingsRp();
            using (var client = CreateClient()) {
                response = await client.GetRestaurantSettingAsync(pRt);
            }

            return response;
        }

        public GetRestaurantSettingByNameRp GetRestaurantSettingByName(GetRestaurantSettingByNameRt pRt) {
            var response = new GetRestaurantSettingByNameRp();
            using (var client = CreateClient()) {
                response = client.GetRestaurantSettingByName(pRt);
            }

            return response;
        }

        public async Task<GetRestaurantSettingByNameRp> GetRestaurantSettingByNameAsync(GetRestaurantSettingByNameRt pRt) {
            var response = new GetRestaurantSettingByNameRp();
            using (var client = CreateClient()) {
                response = await client.GetRestaurantSettingByNameAsync(pRt);
            }

            return response;
        }

        public GetAgentAuthList_ByAgentCodeInForPassengerRp GetAgentAuthList_ByAgentCodeInForPassenger(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt) {
            var response = new GetAgentAuthList_ByAgentCodeInForPassengerRp();
            using (var client = CreateClient()) {
                response = client.GetAgentAuthList_ByAgentCodeInForPassenger(pRt);
            }

            return response;
        }

        public async Task<GetAgentAuthList_ByAgentCodeInForPassengerRp> GetAgentAuthList_ByAgentCodeInForPassengerAsync(GetAgentAuthList_ByAgentCodeInForPassengerRt pRt) {
            var response = new GetAgentAuthList_ByAgentCodeInForPassengerRp();
            using (var client = CreateClient()) {
                response = await client.GetAgentAuthList_ByAgentCodeInForPassengerAsync(pRt);
            }

            return response;
        }

        public GetMUsr_ByIdRp GetMUsr_ById(GetMUsr_ByIdRt pRt) {
            var response = new GetMUsr_ByIdRp();
            using (var client = CreateClient()) {
                response = client.GetMUsr_ById(pRt);
            }

            return response;
        }

        public async Task<GetMUsr_ByIdRp> GetMUsr_ByIdAsync(GetMUsr_ByIdRt pRt) {
            var response = new GetMUsr_ByIdRp();
            using (var client = CreateClient()) {
                response = await client.GetMUsr_ByIdAsync(pRt);
            }

            return response;
        }

        public GetPersonRp GetPerson(GetPersonRt pRt) {
            var response = new GetPersonRp();
            using (var client = CreateClient()) {
                response = client.GetPerson(pRt);
            }
            return response;
        }

        public async Task<GetPersonRp> GetPersonAsync(GetPersonRt pRt) {
            var response = new GetPersonRp();
            using (var client = CreateClient()) {
                response = await client.GetPersonAsync(pRt);
            }
            return response;
        }

        public GetPersonAuthRp GetPersonAuth(GetPersonRt pRt) {
            var response = new GetPersonAuthRp();
            using (var client = CreateClient()) {
                response = client.GetPersonAuth(pRt);
            }
            return response;
        }

        public async Task<GetPersonAuthRp> GetPersonAuthAsync(GetPersonRt pRt) {
            var response = new GetPersonAuthRp();
            using (var client = CreateClient()) {
                response = await client.GetPersonAuthAsync(pRt);
            }
            return response;
        }

        public GetPersonListRp GetPersonList() {
            var response = new GetPersonListRp();
            using (var client = CreateClient()) {
                response = client.GetPersonList();
            }
            return response;
        }

        public async Task<GetPersonListRp> GetPersonListAsync() {
            var response = new GetPersonListRp();
            using (var client = CreateClient()) {
                response = await client.GetPersonListAsync();
            }
            return response;
        }

        public GetHotelRp GetHotel(GetHotelRt pRt) {
            var response = new GetHotelRp();
            using (var client = CreateClient()) {
                response = client.GetHotel(pRt);
            }
            return response;
        }

        public async Task<GetHotelRp> GetHotelAsync(GetHotelRt pRt) {
            var response = new GetHotelRp();
            using (var client = CreateClient()) {
                response = await client.GetHotelAsync(pRt);
            }
            return response;
        }

        public GetHotelRoomRp GetHotelRoom(GetHotelRoomRt pRt) {
            var response = new GetHotelRoomRp();
            using (var client = CreateClient()) {
                response = client.GetHotelRoom(pRt);
            }
            return response;
        }

        public async Task<GetHotelRoomRp> GetHotelRoomAsync(GetHotelRoomRt pRt) {
            var response = new GetHotelRoomRp();
            using (var client = CreateClient()) {
                response = await client.GetHotelRoomAsync(pRt);
            }
            return response;
        }

        public GetRoomAllotmentRp GetRoomAllotment(GetRoomAllotmentRt pRt) {
            var response = new GetRoomAllotmentRp();
            using (var client = CreateClient()) {
                response = client.GetRoomAllotment(pRt);
            }
            return response;
        }

        public async Task<GetRoomAllotmentRp> GetRoomAllotmentAsync(GetRoomAllotmentRt pRt) {
            var response = new GetRoomAllotmentRp();
            using (var client = CreateClient()) {
                response = await client.GetRoomAllotmentAsync(pRt);
            }
            return response;
        }
        public GetRoomAllotmentNoServiceCounterRp GetRoomAllotmentNoServiceCounter(GetRoomAllotmentRt pRt) {
            var response = new GetRoomAllotmentNoServiceCounterRp();
            using (var client = CreateClient()) {
                response = client.GetRoomAllotmentNoServiceCounter(pRt);
            }
            return response;
        }

        public CRM_GetAgentAuthList_ByAgentCodeRp CRM_GetAgentAuthList_ByAgentCode(CRM_GetAgentAuthList_ByAgentCodeRt pRt) {
            var response = new CRM_GetAgentAuthList_ByAgentCodeRp();
            using (var client = CreateClient()) {
                response = client.CRM_GetAgentAuthList_ByAgentCode(pRt);
            }
            return response;
        }

        public async Task<CRM_GetAgentAuthList_ByAgentCodeRp> CRM_GetAgentAuthList_ByAgentCodeAsync(CRM_GetAgentAuthList_ByAgentCodeRt pRt) {
            var response = new CRM_GetAgentAuthList_ByAgentCodeRp();
            using (var client = CreateClient()) {
                response = await client.CRM_GetAgentAuthList_ByAgentCodeAsync(pRt);
            }
            return response;
        }

        public GetTicketCollectionPointRp GetTicketCollectionPoint(GetTicketCollectionPointRt pRt) {
            var response = new GetTicketCollectionPointRp();
            using (var client = CreateClient()) {
                response = client.GetTicketCollectionPoint(pRt);
            }
            return response;
        }

        public async Task<GetTicketCollectionPointRp> GetTicketCollectionPointAsync(GetTicketCollectionPointRt pRt) {
            var response = new GetTicketCollectionPointRp();
            using (var client = CreateClient()) {
                response = await client.GetTicketCollectionPointAsync(pRt);
            }
            return response;
        }

        public GetRouteRp GetRoute(GetRouteRt pRt) {
            var response = new GetRouteRp();
            using (var client = CreateClient()) {
                response = client.GetRoute(pRt);
            }
            return response;
        }

        public async Task<GetRouteRp> GetRouteAsync(GetRouteRt pRt) {
            var response = new GetRouteRp();
            using (var client = CreateClient()) {
                response = await client.GetRouteAsync(pRt);
            }
            return response;
        }

        public GetExpenseTypeRp GetExpenseType(GetExpenseTypeRt pRt) {
            var response = new GetExpenseTypeRp();
            using (var client = CreateClient()) {
                response = client.GetExpenseType(pRt);
            }
            return response;
        }

        public async Task<GetExpenseTypeRp> GetExpenseTypeAsync(GetExpenseTypeRt pRt) {
            var response = new GetExpenseTypeRp();
            using (var client = CreateClient()) {
                response = await client.GetExpenseTypeAsync(pRt);
            }
            return response;
        }

        public GetExpenseSubtypeRp GetExpenseSubtype(GetExpenseSubtypeRt pRt) {
            var response = new GetExpenseSubtypeRp();
            using (var client = CreateClient()) {
                response = client.GetExpenseSubtype(pRt);
            }
            return response;
        }

        public async Task<GetExpenseSubtypeRp> GetExpenseSubtypeAsync(GetExpenseSubtypeRt pRt) {
            var response = new GetExpenseSubtypeRp();
            using (var client = CreateClient()) {
                response = await client.GetExpenseSubtypeAsync(pRt);
            }
            return response;
        }

        public GetVoucherRp GetVoucher(GetVoucherRt pRt) {
            var response = new GetVoucherRp();
            using (var client = CreateClient()) {
                response = client.GetVoucher(pRt);
            }
            return response;
        }

        public async Task<GetVoucherRp> GetVoucherAsync(GetVoucherRt pRt) {
            var response = new GetVoucherRp();
            using (var client = CreateClient()) {
                response = await client.GetVoucherAsync(pRt);
            }
            return response;
        }

        public GetShowRp GetShow(GetShowRt pRt) {
            var response = new GetShowRp();
            using (var client = CreateClient()) {
                response = client.GetShow(pRt);
            }
            return response;
        }

        public async Task<GetShowRp> GetShowAsync(GetShowRt pRt) {
            var response = new GetShowRp();
            using (var client = CreateClient()) {
                response = await client.GetShowAsync(pRt);
            }
            return response;
        }

        public GetPassengerDetailListByTypeRp GetPassengerDetailListByType(GetPassengerDetailListByTypeRt pRt) {
            var response = new GetPassengerDetailListByTypeRp();
            using (var client = CreateClient()) {
                response = client.GetPassengerDetailListByType(pRt);
            }
            return response;
        }

        public async Task<GetPassengerDetailListByTypeRp> GetPassengerDetailListByTypeAsync(GetPassengerDetailListByTypeRt pRt) {
            var response = new GetPassengerDetailListByTypeRp();
            using (var client = CreateClient()) {
                response = await client.GetPassengerDetailListByTypeAsync(pRt);
            }
            return response;
        }

        public GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pRt) {
            var response = new GetDocumentByRowIDRp();
            using (var client = CreateClient()) {
                response = client.GetDocumentByRowID(pRt);
            }
            return response;
        }

        public async Task<GetDocumentByRowIDRp> GetDocumentByRowIDAsync(GetDocumentByRowIDRt pRt) {
            var response = new GetDocumentByRowIDRp();
            using (var client = CreateClient()) {
                response = await client.GetDocumentByRowIDAsync(pRt);
            }
            return response;
        }

        public SetDocumentRp SetDocument(SetDocumentRt pRt) {
            var response = new SetDocumentRp();
            using (var client = CreateClient()) {
                response = client.SetDocument(pRt);
            }
            return response;
        }

        public async Task<SetDocumentRp> SetDocumentAsync(SetDocumentRt pRt) {
            var response = new SetDocumentRp();
            using (var client = CreateClient()) {
                response = await client.SetDocumentAsync(pRt);
            }
            return response;
        }

        public async Task<GetServiceCounterRp> GetServiceCounterAsync(GetServiceCounterRt GetServiceCounterRt) {
            GetServiceCounterRp _rtn = new GetServiceCounterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetServiceCounterAsync(GetServiceCounterRt, LoginInfo.wUsrSysLang);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetServiceCounterRp GetServiceCounter(GetServiceCounterRt GetServiceCounterRt) {
            GetServiceCounterRp _rtn = new GetServiceCounterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetServiceCounter(GetServiceCounterRt, LoginInfo.wUsrSysLang);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAssignedRoomTaskSheetLstRp GetAssignedRoomTaskSheetLst(GetAssignedRoomTaskSheetLstRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetAssignedRoomTaskSheetLst(pRt);
            }
        }

        public GetHotelCheckInLstByHotelChangeRidRp GetHotelCheckInLstByHotelChangeRid(GetHotelCheckInLstByHotelChangeRidRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetHotelCheckInLstByHotelChangeRid(pRt);
            }
        }

        #region Check is RoomNumber existing 
        public GetRoomNoRp CheckRoomNo(GetRoomNoRt pRt) {
            using (var _client = CreateClient()) {
                return _client.CheckRoomNo(pRt);
            }
        }
        #endregion

        #region Cash Transfer
        public GetCashTransferRp GetCashTransfer(GetCashTransferRt pRt) {
            GetCashTransferRp _rtn = new GetCashTransferRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCashTransfer(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetCashTransferLstRp GetCashTransferLst(GetCashTransferLstRt pRt) {
            GetCashTransferLstRp _rtn = new GetCashTransferLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCashTransferLst(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public SetCashTransferRp SetCashTransfer(SetCashTransferRt pRt) {
            SetCashTransferRp _rtn = new SetCashTransferRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCashTransfer(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetCashTransferDtlRp GetCashTransferDtl(GetCashTransferDtlRt pRt) {
            GetCashTransferDtlRp _rtn = new GetCashTransferDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCashTransferDtl(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetCashTransferDtlLstRp GetCashTransferDtlLst(GetCashTransferDtlLstRt pRt) {
            GetCashTransferDtlLstRp _rtn = new GetCashTransferDtlLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCashTransferDtlLst(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public SetCashTransferDtlRp SetCashTransferDtl(SetCashTransferDtlRt pRt) {
            SetCashTransferDtlRp _rtn = new SetCashTransferDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCashTransferDtl(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetBookingByCashTransferRp GetBookingByCashTransfer(GetBookingByCashTransferRt pRt) {
            GetBookingByCashTransferRp _rtn = new GetBookingByCashTransferRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingByCashTransfer(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public ActionCashTransferRp ActionCashTransfer(ActionCashTransferRt pRt) {
            ActionCashTransferRp _rtn = new ActionCashTransferRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.ActionCashTransfer(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public GetAgentChipsByCage_CRMRp GetAgentChipsByCage_CRM(GetAgentChipsByCage_CRMRt pRt) {
            GetAgentChipsByCage_CRMRp _rtn = new GetAgentChipsByCage_CRMRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentChipsByCage_CRM(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }
        public GetAgentHoldAmount_ByCurrCode_CRMRp GetAgentHoldAmount_ByCurrCode_CRM(GetAgentHoldAmount_ByCurrCode_CRMRt pRt) {
            GetAgentHoldAmount_ByCurrCode_CRMRp _rtn = new GetAgentHoldAmount_ByCurrCode_CRMRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentHoldAmount_ByCurrCode_CRM(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public GetCashTransferByBookingRp GetCashTransferByBooking(GetCashTransferByBookingRt pRt) {
            GetCashTransferByBookingRp _rtn = new GetCashTransferByBookingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCashTransferByBooking(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetCashTransferLst_UserControlRp GetCashTransferLst_UserControl(GetCashTransferLst_UserControlRt pRt) {
            GetCashTransferLst_UserControlRp _rtn = new GetCashTransferLst_UserControlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCashTransferLst_UserControl(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCashTransferRp> GetCashTransferAsync(GetCashTransferRt pRt) {
            GetCashTransferRp _rtn = new GetCashTransferRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCashTransferAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCashTransferLstRp> GetCashTransferLstAsync(GetCashTransferLstRt pRt) {
            GetCashTransferLstRp _rtn = new GetCashTransferLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCashTransferLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SetCashTransferRp> SetCashTransferAsync(SetCashTransferRt pRt) {
            SetCashTransferRp _rtn = new SetCashTransferRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCashTransferAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCashTransferDtlRp> GetCashTransferDtlAsync(GetCashTransferDtlRt pRt) {
            GetCashTransferDtlRp _rtn = new GetCashTransferDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCashTransferDtlAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCashTransferDtlLstRp> GetCashTransferDtlLstAsync(GetCashTransferDtlLstRt pRt) {
            GetCashTransferDtlLstRp _rtn = new GetCashTransferDtlLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCashTransferDtlLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SetCashTransferDtlRp> SetCashTransferDtlAsync(SetCashTransferDtlRt pRt) {
            SetCashTransferDtlRp _rtn = new SetCashTransferDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCashTransferDtlAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBookingByCashTransferRp> GetBookingByCashTransferAsync(GetBookingByCashTransferRt pRt) {
            GetBookingByCashTransferRp _rtn = new GetBookingByCashTransferRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBookingByCashTransferAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<ActionCashTransferRp> ActionCashTransferAsync(ActionCashTransferRt pRt) {
            ActionCashTransferRp _rtn = new ActionCashTransferRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.ActionCashTransferAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public async Task<GetCashTransferLst_UserControlRp> GetCashTransferLst_UserControlAsync(GetCashTransferLst_UserControlRt pRt) {
            GetCashTransferLst_UserControlRp _rtn = new GetCashTransferLst_UserControlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCashTransferLst_UserControlAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCashTransferByBookingRp> GetCashTransferByBookingAsync(GetCashTransferByBookingRt pRt) {
            GetCashTransferByBookingRp _rtn = new GetCashTransferByBookingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCashTransferByBookingAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }

        public GetCashTransferCageDtlRp GetCashTransferCageDtl(GetCashTransferCageDtlRt pRt) {
            GetCashTransferCageDtlRp _rtn = new GetCashTransferCageDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCashTransferCageDtl(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        public async Task<GetCashTransferCageDtlRp> GetCashTransferCageDtlAsync(GetCashTransferCageDtlRt pRt) {
            GetCashTransferCageDtlRp _rtn = new GetCashTransferCageDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCashTransferCageDtlAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
                return _rtn;
            }
        }
        public GetCashTransferInAgentLstRp GetCashTransferInAgentLst() {
            GetCashTransferInAgentLstRp _rtn = new GetCashTransferInAgentLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCashTransferInAgentLst();
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        #endregion Cash Transfer

        #region TravelPackageType

        public async Task<GetTravelPackageTypeLstRp> GetTravelPackageTypeLstAsync(GetTravelPackageTypeLstRt GetGetTravelPackageTypeRt) {
            GetTravelPackageTypeLstRp _rtn = new GetTravelPackageTypeLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTravelPackageTypeLstAsync(GetGetTravelPackageTypeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTravelPackageTypeLstRp GetTravelPackageTypeLst(GetTravelPackageTypeLstRt GetGetTravelPackageTypeRt) {
            GetTravelPackageTypeLstRp _rtn = new GetTravelPackageTypeLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTravelPackageTypeLst(GetGetTravelPackageTypeRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion 

        #region Spa

        public GetSpaListRp GetSpaList(GetSpaListRt pGetSpaListRt) {
            GetSpaListRp _rtn = new GetSpaListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetSpaList(pGetSpaListRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #endregion

        #region 部門酒店訂房管理
        public GetDeptRoomRequestHotelLstRp GetDeptRoomRequestHotelLst(GetDeptRoomRequestHotelLstRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetDeptRoomRequestHotelLst(pRt);
            }
        }

        public GetDeptRoomRequestSummaryLstRp GetDeptRoomRequestSummaryLst(GetDeptRoomRequestSummaryLstRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetDeptRoomRequestSummaryLst(pRt);
            }
        }

        public SetDeptRequsetRoomRp SetDeptRequsetRoom(SetDeptRequsetRoomRt pRt) {
            using (var _client = CreateClient()) {
                return _client.SetDeptRequsetRoom(pRt);
            }
        }

        public SetDeptResponseRoomRp SetDeptResponseRoom(SetDeptResponseRoomRt pRt) {
            using (var _client = CreateClient()) {
                return _client.SetDeptResponseRoom(pRt);
            }
        }

        public GetDeptRequestRoomLstRp GetDeptRequestRoomLst(GetDeptRequestRoomLstRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetDeptRequestRoomLst(pRt);
            }
        }

        public GetDeptResponseRoomLstRp GetDeptResponseRoomLst(GetDeptResponseRoomLstRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetDeptResponseRoomLst(pRt);
            }
        }

        public GetDeptRoomCalendarSummaryRp GetDeptRoomCalendarSummary(GetDeptRoomCalendarSummaryRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetDeptRoomCalendarSummary(pRt);
            }
        }

        public GetEventCalendarSummaryRp GetEventCalendarSummary(GetEventCalendarSummaryRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetEventCalendarSummary(pRt);
            }
        }

        public GetRollingAndWinLossForThreeMonthRp GetRollingAndWinLossForThreeMonth(GetRollingAndWinLossForThreeMonthRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetRollingAndWinLossForThreeMonth(pRt);
            }
        }

        public GetAgentIdentityRp GetAgentIdentity(GetAgentIdentityRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetAgentIdentity(pRt);
            }
        }

        public GetDeptRequestRoomByRowIdRp GetDeptRequestRoomByRowId(GetDeptRequestRoomByRowIdRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetDeptRequestRoomByRowId(pRt);
            }
        }
        #endregion
    }
}