//using RollsMary.Data.DataContext.WebApiContext;
//using RollsMary.Data.Infos.WebApi;
using RollsMary.WebAPI.CER.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Http;
using System.Web.Http.Results;
using RollsMary.WebAPI.CER.DataContext;

namespace RollsMary.WebAPI.CER.Controllers.V1 {
	public class CERController : ApiController {
        RollsMary.WebAPI.BNU.Service.CerWebApiInfo __webApiInfo = new RollsMary.WebAPI.BNU.Service.CerWebApiInfo();
		string __licenseKey = "39574982-6f5f-4660-b380-9a687aa36200";

		[ActionName("get_version")]
		[HttpPost]
		public string GetVersion(string licenseKey) {
			if (licenseKey == __licenseKey) {
				return "V1";
			} else {
				return "INVALID_TOKEN";
			}
		}

		[ActionName("cust_buy_chip")]
		[HttpPost]
		public JsonResult<CustBuyChipRp> CustBuyChip([FromBody]Models.CustBuyChipRt pRt) {
			if (pRt.license_key == __licenseKey) {
				CustBuyChipRp _rp = new CustBuyChipRp();
				if (pRt.customer_id == "" || pRt.cust_cname == "" || pRt.comp_no == 0 || pRt.amount == 0) {
					_rp.customer_rid = 0;
					_rp.session_id = 0;
					_rp.code = "1000";
					_rp.msg = "INVALID_INPUT";
				} else {
					List<SetProcessCustExternalRollResult> _lst = new List<SetProcessCustExternalRollResult>();
					long? _CustomerRid = 0;
					long? _CustExternalRollRid = 0;
					int? _ErrCode = 0;
					string _ErrMsg = "";

					_lst = __webApiInfo.SetProcessCustExternalRoll(new SetProcessCustExternalRollRt {
						wLst = new List<Share.Models.SetProcessCustExternalRollModel> { new Share.Models.SetProcessCustExternalRollModel {
											wCompNo = pRt.comp_no,
											wCompType = "BOOKCOINS",
											wCustCName = pRt.cust_cname,
											wCustomerID = pRt.customer_id,
											wAmount = pRt.amount,
											wType = "BUYCHIP",
											wSysStage = '1',
											wSysStatus = 'I',
											wRollTranRid = 0,
											wCustExternalRollDtlRid = 0,
											wUpdBy = 1000000000
											}
										},
						bActionType = 'I',
						bMainCompNo = pRt.comp_no
					},
								ref _ErrCode,
								ref _ErrMsg,
								ref _CustomerRid,
								ref _CustExternalRollRid
								);

					_rp.code = _ErrCode.ToString();
					_rp.msg = (_ErrMsg == "OK") ? "success" : _ErrMsg;
					_rp.customer_rid = _CustomerRid ?? 0;
					_rp.session_id = _CustExternalRollRid ?? 0;
				}
				return Json(_rp);
			} else {
				return Json(new CustBuyChipRp { code = "999", msg = "INVALID_TOKEN", customer_rid = 0, session_id = 0 });
			}
		}


	}
}