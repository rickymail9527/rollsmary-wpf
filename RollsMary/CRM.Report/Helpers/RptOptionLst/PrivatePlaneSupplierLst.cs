using CRM.Report.BookingService;
using CRM.Report.Service;
using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Base.Helpers;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace CRM.Report.Helpers.RptOptionLst {
    public class PrivatePlaneSupplierLst : OptionLstBase {
        public PrivatePlaneSupplierLst() {
            if (Options == null) {
                Options = new List<Option> {
                   new Option { Title = string.Empty, Key = " " }
                };

                //hotel
                {
                    var request = new GetHotelRt() {
                        pStatus = 'A',
                        bLangCd = LoginInfo.wUsrSysLang,
                        bPageNum = 1,
                        bPageSize = 999
                    };
                    var shareRepository = new ShareRepository();
                    var response = shareRepository.GetHotel(request);

                    if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                        Options.AddRange(response.wLst.Select(item => new Option { Title = $"{item.wCode} - {item.wName}(Hotel)", Key = $"HO-{item.RowID}" }));
                    }
                }

                //travel
                {
                    var request = new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang };
                    var repository = new BookingRepository();
                    var response = repository.GetTravelAgencyList();
                    if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                        Options.AddRange(
                            response.wLst.Where(item => item.wIsAirTic == 'Y')
                                         .Select(item => new Option { Title = $"{item.wCode} - {item.wName}(Travel Agency)", Key = $"TA-{item.RowID}" })
                        );
                    }
                }
            }
        }
    }
}
