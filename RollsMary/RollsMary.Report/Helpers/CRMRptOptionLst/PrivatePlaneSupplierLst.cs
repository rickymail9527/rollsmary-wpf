using RollsMary.Base.Helpers;
using RollsMary.Report.CRMReportService;
using RollsMary.Report.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class PrivatePlaneSupplierLst : OptionLstBase {
        public PrivatePlaneSupplierLst() {
            if (Options == null) {
                Options = new List<Option> {
                   new NestOption { Title = string.Empty, Key = " " }
                };

                //travel
                {
                    var repository = new CRMReportRepository();
                    var response = repository.GetTravelAgencyLst();
                    if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                        Options.Add(
                            new NestOption {
                                Key = "TA",
                                Title = "TA - Travel Agency",
                                ComboBoxOptions = new List<Option> { new Option { Key = " ", Title = string.Empty } }.Union(
                                    response.wLst.Where(item => item.wStatus == 'A' && item.wIsPrivatePlane == 'Y').OrderBy(item => item.wName)
                                                 .Select(item => new Option { Title = $"{item.wCode} - {item.wName}", Key = $"{item.RowID}" })).ToList()
                            });
                    }
                }

                //hotel
                {
                    var request = new GetHotelLst_ReportRt() {
                        pLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };
                    var repository = new CRMReportRepository();
                    var response = repository.GetHotelLst(request);

                    if (response.msg.Equals("OK") && response.wLst?.Length > 0) {
                        Options.Add(
                            new NestOption {
                                Key = "HO",
                                Title = "HO - Hotel",
                                ComboBoxOptions = new List<Option> { new Option { Key = " ", Title = string.Empty } }.Union(response.wLst.OrderBy(item => item.wName)
                                                          .Select(item => new Option { Title = $"{item.wCode} - {item.wName}", Key = $"{item.RowID}" })).ToList()
                            }
                        );
                    }
                }
            }
        }
    }
}
