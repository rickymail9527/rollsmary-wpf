using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.DataContext.StaticSysContext;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data.Linq;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Interop;
using System.Windows.Media.Imaging;

namespace RollsMary.Data.Infos.Report {
    public class ExRptMDAgentInfo : BaseExcelReport, IExcelReport {


        public ExRptMDAgentInfo(NameValueCollection valCollect) {
            __valCollect = valCollect;
            InitParam();
        }

        private MemoryStream getPhoto(long pRefID, string pCatgory, string pType, int? pPageSize, int? pPageNum) {
            ReportInfo _info = new ReportInfo();
            List<byte[]> wByteFileLst;
            byte[] wBytePhoto;

            List<GetDocumentByCategoryTypeResult> LstDCTR = _info.GetDocumentByCategoryType(pRefID, pCatgory, pType, pPageSize, pPageNum);

            wByteFileLst = new System.Collections.Generic.List<byte[]>();
            if (LstDCTR.Count() > 0) {
                foreach (GetDocumentByCategoryTypeResult wResult in LstDCTR) {
                    Binary bin = wResult.wFileData;
                    wByteFileLst.Add(bin.ToArray());
                }

                wBytePhoto = wByteFileLst[0];

                return new MemoryStream(wBytePhoto);
            }

            return null;
        }
        public byte[] ExportExcelReport() {

            string pRefNo = "";
            string pIsPDF = "";
            string pUsrID = "";
            if (__valCollect["pRefNo"] is string) pRefNo = __valCollect["pRefNo"].ToString();
            if (__valCollect["pIsPDF"] is string) pIsPDF = __valCollect["pIsPDF"].ToString();
            if (__valCollect["pUsrID"] is string) pUsrID = __valCollect["pUsrID"].ToString();




            string _templatePath = __currDirectory + "ExcelTemplate\\ExRptMDINFO_TEMPLATE.xlsx"; // Server.MapPath("~/ExcelTemplate/RptIOUPenaltyPreview.xlsx");
            __excel = ExcelFile.Load(_templatePath);
            ReportInfo _info = new ReportInfo();

            try {

                var _TaskMDLst = Task.Run(() => _info.GetEAgentMDLst(pRefNo, "", 0, 0, "", "").ToList());
                Task.WaitAll(_TaskMDLst);
                GetEAgentMDLstResult GetEAgentMDLstRst = _TaskMDLst.Result.FirstOrDefault();

                var _Task_MDInfo = Task.Run(() => _info.GetEAgentMDInfo(GetEAgentMDLstRst.RowID, GetEAgentMDLstRst.wAgentCodeIn, GetEAgentMDLstRst.wIDNo).ToList());
                var _Task_MDCompInfo = Task.Run(() => _info.GetEAgentMDCompInfo(GetEAgentMDLstRst.RowID).ToList());
                var _Task_MDOtherInfo = Task.Run(() => _info.GetEAgentMDOtherInfo(GetEAgentMDLstRst.RowID).ToList());
                var _Task_MDTel = Task.Run(() => _info.GetAgentMDTel(GetEAgentMDLstRst.RowID, "").ToList());
                var _Task_MDTeamList = Task.Run(() => _info.GetTeamList_Base(GetEAgentMDLstRst.wTeamName, GetEAgentMDLstRst.wDeptRid, "", "", "A").ToList());
                var _Task_CallingLst = Task.Run(() => _info.GetUsrSMSTel_ByAgentCodeIn(GetEAgentMDLstRst.wAgentCodeIn).ToList());
                Task.WaitAll(_Task_MDInfo, _Task_MDCompInfo, _Task_MDOtherInfo, _Task_MDTel, _Task_MDTeamList, _Task_CallingLst);

                GetEAgentMDInfoResult GetEAgentMDInfoRst = _Task_MDInfo.Result.FirstOrDefault();
                GetEAgentMDCompInfoResult GetEAgentMDCompInfoRst = _Task_MDCompInfo.Result.FirstOrDefault();
                List<GetEAgentMDOtherInfoResult> GetEAgentMDOtherInfoLst = _Task_MDOtherInfo.Result;
                List<GetAgentMDTelResult> GetAgentMDTel = _Task_MDTel.Result;
                GetTeamList_BaseResult GetTeamList_Base = _Task_MDTeamList.Result.FirstOrDefault();
                List<GetUsrSMSTel_ByAgentCodeInResult> CallingLst = _Task_CallingLst.Result;
                MemoryStream wPhoto = new MemoryStream();
                try {
                    wPhoto = getPhoto(Convert.ToInt64(GetEAgentMDLstRst.RowID), FileCategory.AgentMD.ToString(), FileType.PHOTO.ToString(), 20, 1);
                } catch (Exception ex) {

                }

                int _excelSheet = 0;

                ExcelWorksheet _ws = __excel.Worksheets[_excelSheet];
                _excelSheet++;
                //MD跟進人
                _ws.Cells["B3"].Value = Lang.txtHistoryEditCount + " : " + GetEAgentMDLstRst.wEditCount;
                _ws.Cells["C3"].Value = Lang.txtNumber + " : " + GetEAgentMDLstRst.wRefNo;
                _ws.Cells["E3"].Value = Lang.txtApproveStatus + " : " + (GetEAgentMDLstRst.wStatus == 'C' ? Lang.txtIsApprove : Lang.txtNotApprove);
                _ws.Cells["F3"].Value = Lang.txtSupervisor + GetTeamList_Base.wManagerCName;
                _ws.Cells["H3"].Value = Lang.txtPrintDate + " : " + DateTime.Now.ToString("yyyy/MM/dd");
                _ws.Cells["C5"].Value = GetEAgentMDLstRst.wFollowByCName;
                _ws.Cells["C6"].Value = GetEAgentMDLstRst.wTeamName;
                _ws.Cells["C7"].Value = GetEAgentMDLstRst.wFollowDt.ToString("yyyy/MM/dd");
                _ws.Cells["G5"].Value = GetEAgentMDLstRst.wUsrId;
                _ws.Cells["G6"].Value = GetEAgentMDLstRst.wTitle;
                _ws.Cells["G7"].Value = GetEAgentMDLstRst.wPrivateTelCountryCode + "-" + GetEAgentMDLstRst.wPrivateTel;

                //申請目的
                string apply1 = GetEAgentMDOtherInfoLst.Where(x => x.wSeq == 1 && x.wCategory == "APPLY").Select(x => x.wDetailValue).FirstOrDefault();
                string apply2 = GetEAgentMDOtherInfoLst.Where(x => x.wSeq == 2 && x.wCategory == "APPLY").Select(x => x.wDetailValue).FirstOrDefault();
                string apply3 = GetEAgentMDOtherInfoLst.Where(x => x.wSeq == 3 && x.wCategory == "APPLY").Select(x => x.wDetailValue).FirstOrDefault();
                string apply4 = GetEAgentMDOtherInfoLst.Where(x => x.wSeq == 4 && x.wCategory == "APPLY").Select(x => x.wDetailValue).FirstOrDefault();
                string apply5 = GetEAgentMDOtherInfoLst.Where(x => x.wSeq == 5 && x.wCategory == "APPLY").Select(x => x.wDetailValue).FirstOrDefault();
                string apply6 = GetEAgentMDOtherInfoLst.Where(x => x.wSeq == 6 && x.wCategory == "APPLY").Select(x => x.wDetailValue).FirstOrDefault();
                if (!string.IsNullOrEmpty(apply1))
                    _ws.Cells["C10"].Value = MDApplyOptLst.Options.Where(x => x.Key == apply1).Select(x => x.Title).FirstOrDefault();
                if (!string.IsNullOrEmpty(apply2))
                    _ws.Cells["C11"].Value = MDApplyOptLst.Options.Where(x => x.Key == apply2).Select(x => x.Title).FirstOrDefault();
                if (!string.IsNullOrEmpty(apply3))
                    _ws.Cells["C12"].Value = MDApplyOptLst.Options.Where(x => x.Key == apply3).Select(x => x.Title).FirstOrDefault();
                if (!string.IsNullOrEmpty(apply4))
                    _ws.Cells["G10"].Value = MDApplyOptLst.Options.Where(x => x.Key == apply4).Select(x => x.Title).FirstOrDefault();
                if (!string.IsNullOrEmpty(apply5))
                    _ws.Cells["G11"].Value = MDApplyOptLst.Options.Where(x => x.Key == apply5).Select(x => x.Title).FirstOrDefault();
                if (!string.IsNullOrEmpty(apply6))
                    _ws.Cells["G12"].Value = MDApplyOptLst.Options.Where(x => x.Key == apply6).Select(x => x.Title).FirstOrDefault();

                //_ws.HorizontalPageBreaks.Add(13);
                //申請人資料
                string wAccountType = (string)(new OptionConverter().Convert(GetEAgentMDLstRst.wAgentLevel, new AgentAccountTypeLst().GetType(), AgentAccountTypeLst.Options_All, null));
                string wAgentType = (string)(new OptionConverter().Convert(GetEAgentMDLstRst.wAgentType, new AgentGamblersOptLst().GetType(), AgentGamblersOptLst.Options, null));
                _ws.Cells["C15"].Value = GetEAgentMDLstRst.wAgentCode_Display;
                _ws.Cells["C16"].Value = GetEAgentMDLstRst.wCName;
                _ws.Cells["C17"].Value = wAccountType;
                _ws.Cells["G15"].Value = wAgentType;
                _ws.Cells["G16"].Value = GetEAgentMDInfoRst.wFeature;

                string wSex = (string)(new OptionConverter().Convert(GetEAgentMDInfoRst.wSex, new SexOptLst().GetType(), SexOptLst.Options, null));
                _ws.Cells["C19"].Value = GetEAgentMDInfoRst.wCName;
                _ws.Cells["C20"].Value = GetEAgentMDInfoRst.wNickName;
                _ws.Cells["C21"].Value = wSex;
                if (GetEAgentMDInfoRst.wBirthDate != null)
                    _ws.Cells["C22"].Value = GetEAgentMDInfoRst.wBirthDate.Value.ToString("yyyy/MM/dd");
                _ws.Cells["C23"].Value = GetEAgentMDInfoRst.wNationalityName;
                _ws.Cells["C24"].Value = GetEAgentMDInfoRst.wIDNo;
                if (GetEAgentMDInfoRst.wPassptExpiry != null)
                    _ws.Cells["C25"].Value = GetEAgentMDInfoRst.wPassptExpiry.Value.ToString("yyyy/MM/dd");
                _ws.Cells["C26"].Value = GetEAgentMDInfoRst.wLangName;

                string Contact = "";
                foreach (var item in CallingLst.Select(x => new { x.wDialCode, x.wTel }).Distinct()) {
                    string _tel = "";
                    _tel = item.wDialCode + "-" + item.wTel;
                    if (Contact != "") _tel = "," + Environment.NewLine + _tel;
                    Contact = Contact + _tel;
                }

                _ws.Cells["C27"].Value = Contact;

                if (GetAgentMDTel != null) {
                    _ws.Cells["C28"].Value = GetAgentMDTel.Where(x => x.wType == "URGENT").Select(x => x.wDialCode).FirstOrDefault() + "-" +
                                            GetAgentMDTel.Where(x => x.wType == "URGENT").Select(x => x.wTel).FirstOrDefault();

                    string _relate = GetAgentMDTel.Where(x => x.wType == "URGENT").Select(x => x.wRelation).FirstOrDefault();
                    if (!string.IsNullOrEmpty(_relate))
                        _ws.Cells["D29"].Value = Share.Global.OptionLst.RelationOptLst.Options.Where(x => x.Key == _relate).FirstOrDefault().Title;
                }



                string eContact = "";

                eContact = string.IsNullOrEmpty(GetEAgentMDInfoRst.wEmail) ? "" : Lang.txtEmail + ": " + GetEAgentMDInfoRst.wEmail;
                eContact += string.IsNullOrEmpty(GetEAgentMDInfoRst.wSMS_Remark) ? "" : ", " + Lang.txtSMS + ": " + GetEAgentMDInfoRst.wSMS_Remark;
                eContact += string.IsNullOrEmpty(GetEAgentMDInfoRst.wQQ) ? "" : ", " + "QQ" + ": " + GetEAgentMDInfoRst.wQQ;
                eContact += string.IsNullOrEmpty(GetEAgentMDInfoRst.wWeChat) ? "" : ", " + Lang.wWeChat + ": " + GetEAgentMDInfoRst.wWeChat;
                eContact += string.IsNullOrEmpty(GetEAgentMDInfoRst.wWhatsapp) ? "" : ", " + "WhatsApp" + ": " + GetEAgentMDInfoRst.wWhatsapp;
                eContact += string.IsNullOrEmpty(GetEAgentMDInfoRst.wLine) ? "" : ", " + "Line" + ": " + GetEAgentMDInfoRst.wLine;

                _ws.Cells["C30"].Value = eContact;

                _ws.Cells["D31"].Value = GetEAgentMDInfoRst.wNationalityName;

                string _address = "";
                _address = GetEAgentMDInfoRst.wProvinceCName;
                if (_address != "" && !string.IsNullOrEmpty(GetEAgentMDInfoRst.wCityCName))
                    _address = _address + "/" + GetEAgentMDInfoRst.wCityCName;
                if (_address != "" && !string.IsNullOrEmpty(GetEAgentMDInfoRst.wCountyCName))
                    _address = _address + "/" + GetEAgentMDInfoRst.wCountyCName;

                _ws.Cells["D32"].Value = _address;
                _ws.Cells["D33"].Value = GetEAgentMDInfoRst.wAddress;
                _ws.Cells["D34"].Value = GetEAgentMDInfoRst.wPostCode;
                if (GetEAgentMDInfoRst.wAccountBook != null)
                    _ws.Cells["C36"].Value = HasNotOptLst.Options.Where(x => x.Key == GetEAgentMDInfoRst.wAccountBook.ToString()).FirstOrDefault().Title;
                _ws.Cells["F36"].Value = GetEAgentMDInfoRst.wAccountBookRemark;

                string _Character = "";
                if (GetEAgentMDInfoRst.wCharacter != null)
                    foreach (var item in GetEAgentMDInfoRst.wCharacter.Split(',')) {
                        string cha = "";
                        cha = CustCharOptLst.Options.Where(x => x.Key == item).Select(x => x.Title).FirstOrDefault() ?? "";
                        if (_Character != "") cha = ", " + cha;

                        _Character = _Character + cha;

                    }

                _ws.Cells["C37"].Value = _Character;

                var _image = new BitmapImage();
                double _imageSizeRate = 0;
                double _imageResizeWidth = 0;
                double _imageResizeHeight = 0;

                double _ImageWidth = 0;
                double _ImageHeight = 0;

                if (wPhoto != null) {
                    _image.BeginInit();
                    _image.StreamSource = wPhoto;
                    _image.EndInit();

                    _imageSizeRate = 320 / _image.Width;
                    _imageResizeWidth = _image.Width * _imageSizeRate;
                    _imageResizeHeight = _image.Height * _imageSizeRate;

                    //_image.StreamSource = ;
                }

                if (wPhoto != null && pIsPDF == "N")
                    _ws.Pictures.Add(wPhoto, PositioningMode.FreeFloating,
                    new AnchorCell(_ws.Columns["F"], _ws.Rows[21], 800000, 25000), 270, 229,
                    ExcelPictureFormat.Jpeg);
                else { //PDF
                    if (wPhoto != null) {
                        MemoryStream _imageMem = CropImage(_image, _imageResizeHeight, _imageResizeWidth, ref _ImageHeight, ref _ImageWidth);

                        _ws.Pictures.Add(_imageMem, PositioningMode.FreeFloating,
                            new AnchorCell(_ws.Columns["F"], _ws.Rows[21], 800000, 25000), (int)_ImageWidth, (int)_ImageHeight,
                            ExcelPictureFormat.Jpeg);
                    }
                }




                _ws.HorizontalPageBreaks.Add(38);

                //公司資訊
                if (GetEAgentMDCompInfoRst.wWorkInfo != null)
                    _ws.Cells["C40"].Value = EmployStatusOptLst.Options.Where(x => x.Key == GetEAgentMDCompInfoRst.wWorkInfo.ToString()).FirstOrDefault().Title;
                _ws.Cells["C41"].Value = GetEAgentMDCompInfoRst.wCompName;
                if (GetEAgentMDCompInfoRst.wIsListed != null)
                    _ws.Cells["C42"].Value = YesNoOptLst.Options.Where(x => x.Key == GetEAgentMDCompInfoRst.wIsListed.ToString()).FirstOrDefault().Title;
                _ws.Cells["E42"].Value = GetEAgentMDCompInfoRst.wListedNo;
                if (GetEAgentMDCompInfoRst.wCompScale != null)
                    _ws.Cells["C43"].Value = ScaleOptLst.Options.Where(x => x.Key == GetEAgentMDCompInfoRst.wCompScale.ToString()).FirstOrDefault().Title;
                if (GetEAgentMDCompInfoRst.wCompType != null)
                    _ws.Cells["C44"].Value = EnterpriseTypeOptLst.Options.Where(x => x.Key == GetEAgentMDCompInfoRst.wCompType.ToString()).FirstOrDefault().Title;
                if (GetEAgentMDCompInfoRst.wBusiness != null)
                    _ws.Cells["C45"].Value = BusinessOperationsOptLst.Options.Where(x => x.Key == GetEAgentMDCompInfoRst.wBusiness.ToString()).FirstOrDefault().Title;
                if (GetEAgentMDCompInfoRst.wHasAssetCert != null)
                    _ws.Cells["C46"].Value = YesNoOptLst.Options.Where(x => x.Key == GetEAgentMDCompInfoRst.wHasAssetCert.ToString()).FirstOrDefault().Title;
                _ws.Cells["G40"].Value = GetEAgentMDCompInfoRst.wPosition;
                if (GetAgentMDTel != null) {
                    _ws.Cells["G41"].Value = GetAgentMDTel.Where(x => x.wType == "COMP").Select(x => x.wDialCode).FirstOrDefault() + "-" +
                                            GetAgentMDTel.Where(x => x.wType == "COMP").Select(x => x.wTel).FirstOrDefault();
                }
                _ws.Cells["G42"].Value = GetEAgentMDCompInfoRst.wNationalityName;
                _ws.Cells["G43"].Value = GetEAgentMDCompInfoRst.wEstablishment;
                _ws.Cells["G44"].Value = DateTime.Now.Year - Convert.ToInt32(GetEAgentMDCompInfoRst.wEstablishment);
                if (GetEAgentMDCompInfoRst.wCompAsset != null)
                    _ws.Cells["G45"].Value = TurnoverOptLst.Options.Where(x => x.Key == GetEAgentMDCompInfoRst.wCompAsset.ToString()).FirstOrDefault().Title;

                _ws.Cells["D47"].Value = GetEAgentMDCompInfoRst.wNationalityName;

                _address = GetEAgentMDCompInfoRst.wProvinceCName;
                if (_address != "" && !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wCityCName))
                    _address = _address + "/" + GetEAgentMDCompInfoRst.wCityCName;
                if (_address != "" && !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wCountyCName))
                    _address = _address + "/" + GetEAgentMDCompInfoRst.wCountyCName;

                _ws.Cells["D48"].Value = _address;
                _ws.Cells["D49"].Value = GetEAgentMDCompInfoRst.wStreetCode;
                _ws.Cells["D50"].Value = GetEAgentMDCompInfoRst.wHouse;
                _ws.Cells["D51"].Value = GetEAgentMDCompInfoRst.wBuilding;
                _ws.Cells["D52"].Value = GetEAgentMDCompInfoRst.wBlock;
                _ws.Cells["G52"].Value = GetEAgentMDCompInfoRst.wFloor;
                _ws.Cells["D53"].Value = GetEAgentMDCompInfoRst.wPostCode;



                int _startRow = 58;
                string _TimeYearMth = Lang.wTime + Environment.NewLine + "(" + Lang.txtYYMM + " - " + Lang.txtYYMM + ")";
                string _agentCol = Lang.txtAccName + " & " + Lang.txtAgentCode;
                List<GetRptLookUpResult> _MDCompLst = _info.GetRptLookUpList("", "MDCOMP", "", "");
                //過往博彩經驗歷史
                //營運經驗
                if (GetEAgentMDInfoRst.wAgentExperience != null)
                    _ws.Cells["H56"].Value = IntermediaryGamingYearsOptLst.Options.Where(x => x.Key == GetEAgentMDInfoRst.wAgentExperience).FirstOrDefault().Title;

                _ws.Cells["B" + _startRow].Value = _TimeYearMth;
                FormatColumnHeader(_ws, _startRow, 1, 2, "B");
                _ws.Cells["D" + _startRow].Value = Lang.txtCasino;
                FormatColumnHeader(_ws, _startRow, 3, 3, "D");
                _ws.Cells["E" + _startRow].Value = Lang.txtOtherCasino;
                FormatColumnHeader(_ws, _startRow, 4, 4, "E");
                _ws.Cells["F" + _startRow].Value = _agentCol;
                FormatColumnHeader(_ws, _startRow, 5, 5, "F");
                _ws.Cells["G" + _startRow].Value = Lang.txtHighestOperate + Environment.NewLine + Lang.global_txtAmount10k;
                FormatColumnHeader(_ws, _startRow, 6, 6, "G");
                _ws.Cells["H" + _startRow].Value = Lang.txtAvgOperate + Environment.NewLine + Lang.global_txtAmount10k;
                FormatColumnHeader(_ws, _startRow, 7, 7, "H");
                _ws.Cells["I" + _startRow].Value = Lang.wCurrency;
                FormatColumnHeader(_ws, _startRow, 8, 8, "I");

                _startRow++;

                foreach (var item in GetEAgentMDOtherInfoLst.Where(x => x.wCategory == "OPERATE").OrderBy(x => x.wSeq)) {

                    _ws.Cells["B" + _startRow].Value = item.wStartDateTime.Value.ToString("yyyy/MM") + " - " + item.wEndDateTime.Value.ToString("yy/MM");
                    FormatDtl(_ws, _startRow, 1, 2, "B");
                    _ws.Cells["D" + _startRow].Value = _MDCompLst.Where(x => x.wCode == item.wOtherComp).FirstOrDefault().wTitle;
                    FormatDtl(_ws, _startRow, 3, 3, "D");
                    _ws.Cells["E" + _startRow].Value = item.wOtherCasino;
                    FormatDtl(_ws, _startRow, 4, 4, "E");
                    _ws.Cells["F" + _startRow].Value = item.wAgentCode;
                    FormatDtl(_ws, _startRow, 5, 5, "F");
                    _ws.Cells["G" + _startRow].Value = Format10k(item.wOperateTopAmt);
                    FormatDtl(_ws, _startRow, 6, 6, "G");
                    _ws.Cells["H" + _startRow].Value = Format10k(item.wOperateAvgAmt);
                    FormatDtl(_ws, _startRow, 7, 7, "H");
                    _ws.Cells["I" + _startRow].Value = item.wCurrCName;
                    FormatDtl(_ws, _startRow, 8, 8, "I");


                    _startRow++;
                }

                //其他廳轉碼


                _ws.Cells["B" + _startRow].Value = Lang.txtOtherCageRolling;
                FormatSubHeader(_ws, _startRow);
                _startRow++;
                _ws.Cells["B" + _startRow].Value = _TimeYearMth;
                FormatColumnHeader(_ws, _startRow, 1, 2, "B");
                _ws.Cells["D" + _startRow].Value = Lang.txtCasino;
                FormatColumnHeader(_ws, _startRow, 3, 3, "D");
                _ws.Cells["E" + _startRow].Value = Lang.txtOtherCasino;
                FormatColumnHeader(_ws, _startRow, 4, 4, "E");
                _ws.Cells["F" + _startRow].Value = _agentCol;
                FormatColumnHeader(_ws, _startRow, 5, 5, "F");
                _ws.Cells["G" + _startRow].Value = Lang.txtYearRollingM;
                FormatColumnHeader(_ws, _startRow, 6, 7, "G");
                _ws.Cells["I" + _startRow].Value = Lang.wCurrency;
                FormatColumnHeader(_ws, _startRow, 8, 8, "I");

                _startRow++;
                foreach (var item in GetEAgentMDOtherInfoLst.Where(x => x.wCategory == "OTHERROLLING").OrderBy(x => x.wSeq)) {

                    _ws.Cells["B" + _startRow].Value = item.wStartDateTime.Value.ToString("yyyy/MM") + " - " + item.wEndDateTime.Value.ToString("yyyy/MM");
                    FormatDtl(_ws, _startRow, 1, 2, "B");
                    _ws.Cells["D" + _startRow].Value = _MDCompLst.Where(x => x.wCode == item.wOtherComp).FirstOrDefault().wTitle;
                    FormatDtl(_ws, _startRow, 3, 3, "D");
                    _ws.Cells["E" + _startRow].Value = item.wOtherCasino;
                    FormatDtl(_ws, _startRow, 4, 4, "E");
                    _ws.Cells["F" + _startRow].Value = item.wAgentCode;
                    FormatDtl(_ws, _startRow, 5, 5, "F");
                    _ws.Cells["G" + _startRow].Value = Format10k(item.wRollingYearAmt);
                    FormatDtl(_ws, _startRow, 6, 7, "G");
                    _ws.Cells["I" + _startRow].Value = item.wCurrCName;
                    FormatDtl(_ws, _startRow, 8, 8, "I");

                    _startRow++;
                }
                //其他賭廳有合作
                _ws.Cells["B" + _startRow].Value = Lang.txtOtherCageCooperate;
                FormatSubHeader(_ws, _startRow);
                _startRow++;

                _ws.Cells["B" + _startRow].Value = _TimeYearMth;
                FormatColumnHeader(_ws, _startRow, 1, 2, "B");
                _ws.Cells["D" + _startRow].Value = Lang.txtPatherCasino;
                FormatColumnHeader(_ws, _startRow, 3, 3, "D");
                _ws.Cells["E" + _startRow].Value = Lang.txtOtherCasino;
                FormatColumnHeader(_ws, _startRow, 4, 4, "E");
                _ws.Cells["F" + _startRow].Value = Lang.txtCommissionSetting;
                FormatColumnHeader(_ws, _startRow, 5, 5, "F");
                _ws.Cells["G" + _startRow].Value = Lang.txtCooperateContent;
                FormatColumnHeader(_ws, _startRow, 6, 8, "G");
                _startRow++;

                foreach (var item in GetEAgentMDOtherInfoLst.Where(x => x.wCategory == "OTHERCASINO").OrderBy(x => x.wSeq)) {

                    _ws.Cells["B" + _startRow].Value = item.wStartDateTime.Value.ToString("yyyy/MM") + " - " + item.wEndDateTime.Value.ToString("yy/MM");
                    FormatDtl(_ws, _startRow, 1, 2, "B");
                    _ws.Cells["D" + _startRow].Value = _MDCompLst.Where(x => x.wCode == item.wOtherComp).FirstOrDefault().wTitle;
                    FormatDtl(_ws, _startRow, 3, 3, "D");
                    _ws.Cells["F" + _startRow].Value = item.wDetailValue;
                    FormatDtl(_ws, _startRow, 4, 4, "E");
                    _ws.Cells["E" + _startRow].Value = item.wOtherCasino;
                    FormatDtl(_ws, _startRow, 5, 5, "F");
                    _ws.Cells["G" + _startRow].Value = item.wDetailRemark;
                    FormatDtl(_ws, _startRow, 6, 8, "G");

                    _startRow++;
                }
                //賭廳有借貸額
                _ws.Cells["B" + _startRow].Value = Lang.txtOtherCageCooperate;
                FormatSubHeader(_ws, _startRow);
                _startRow++;

                _ws.Cells["B" + _startRow].Value = _TimeYearMth;
                FormatColumnHeader(_ws, _startRow, 1, 2, "B");
                _ws.Cells["D" + _startRow].Value = Lang.txtCasino;
                FormatColumnHeader(_ws, _startRow, 3, 3, "D");
                _ws.Cells["F" + _startRow].Value = Lang.txtMarkerAmount10K;
                FormatColumnHeader(_ws, _startRow, 4, 4, "E");
                _ws.Cells["E" + _startRow].Value = Lang.txtOtherCasino;
                FormatColumnHeader(_ws, _startRow, 5, 5, "F");
                _ws.Cells["G" + _startRow].Value = Lang.txtArrears_M;
                FormatColumnHeader(_ws, _startRow, 6, 6, "G");
                _ws.Cells["H" + _startRow].Value = Lang.txtOverPeriodDayCount;
                FormatColumnHeader(_ws, _startRow, 7, 7, "H");
                _ws.Cells["I" + _startRow].Value = Lang.wCurrency;
                FormatColumnHeader(_ws, _startRow, 8, 8, "I");
                _startRow++;

                foreach (var item in GetEAgentMDOtherInfoLst.Where(x => x.wCategory == "CASINOCREDIT").OrderBy(x => x.wSeq)) {

                    _ws.Cells["B" + _startRow].Value = item.wStartDateTime.Value.ToString("yyyy/MM") + " - " + item.wEndDateTime.Value.ToString("yy/MM");
                    FormatDtl(_ws, _startRow, 1, 2, "B");
                    _ws.Cells["D" + _startRow].Value = _MDCompLst.Where(x => x.wCode == item.wOtherComp).FirstOrDefault().wTitle;
                    FormatDtl(_ws, _startRow, 3, 3, "D");
                    _ws.Cells["F" + _startRow].Value = Format10k(item.wCreditAmt);
                    FormatDtl(_ws, _startRow, 4, 4, "E");
                    _ws.Cells["E" + _startRow].Value = item.wOtherCasino;
                    FormatDtl(_ws, _startRow, 5, 5, "F");
                    _ws.Cells["G" + _startRow].Value = Format10k(item.wOutstandingAmt);
                    FormatDtl(_ws, _startRow, 6, 6, "G");
                    _ws.Cells["H" + _startRow].Value = item.wCreditDay;
                    FormatDtl(_ws, _startRow, 7, 7, "H");
                    _ws.Cells["I" + _startRow].Value = item.wCurrCName;
                    FormatDtl(_ws, _startRow, 8, 8, "I");

                    _startRow++;
                }

                //見客接觸歷史
                _startRow++;
                _ws.Cells["B" + _startRow].Value = Lang.txtPart6_MeetCustomerHistory;
                FormatHeader(_ws, _startRow);
                _startRow++;
                _ws.Cells["B" + _startRow].Value = Lang.txtMeetCustomerHistory;
                FormatSubHeader(_ws, _startRow);
                _startRow++;


                _ws.Cells["B" + _startRow].Value = Lang.txtMeetUpDate + Environment.NewLine + Lang.txtYYMMdd;
                FormatColumnHeader(_ws, _startRow, 1, 1, "B");
                _ws.Cells["C" + _startRow].Value = Lang.wContactLocation;
                FormatColumnHeader(_ws, _startRow, 2, 2, "C");
                _ws.Cells["D" + _startRow].Value = Lang.txtApprovedSubject;
                FormatColumnHeader(_ws, _startRow, 3, 3, "D");
                _ws.Cells["E" + _startRow].Value = Lang.txtCreditLimited;
                FormatColumnHeader(_ws, _startRow, 4, 4, "E");
                _ws.Cells["F" + _startRow].Value = Lang.wCreditDate + Environment.NewLine + Lang.txtYYMMdd;
                FormatColumnHeader(_ws, _startRow, 5, 5, "F");
                _ws.Cells["G" + _startRow].Value = Lang.txtConverContent;
                FormatColumnHeader(_ws, _startRow, 6, 7, "G");
                _ws.Cells["I" + _startRow].Value = Lang.wStaffFollowed;
                FormatColumnHeader(_ws, _startRow, 8, 8, "I");
                _startRow++;

                foreach (var item in GetEAgentMDOtherInfoLst.Where(x => x.wCategory == "MEETHISTORY").OrderBy(x => x.wSeq)) {

                    _ws.Cells["B" + _startRow].Value = item.wStartDateTime.Value.ToString("yyyy/MM/dd");
                    FormatDtl(_ws, _startRow, 1, 1, "B");
                    _ws.Cells["C" + _startRow].Value = item.wDetailValue;
                    FormatDtl(_ws, _startRow, 2, 2, "C");
                    if (item.wCreditItem != null)
                        _ws.Cells["D" + _startRow].Value = MDApplyOptLst.Options.Where(x => x.Key == item.wCreditItem).Select(x => x.Title).FirstOrDefault();
                    FormatDtl(_ws, _startRow, 3, 3, "D");
                    _ws.Cells["E" + _startRow].Value = Format10k(item.wCreditAmt);
                    FormatDtl(_ws, _startRow, 4, 4, "E");
                    _ws.Cells["F" + _startRow].Value = item.wCreditDate.Value.ToString("yyyy/MM/dd");
                    FormatDtl(_ws, _startRow, 5, 5, "F");
                    _ws.Cells["G" + _startRow].Value = item.wDetailRemark;
                    FormatDtl(_ws, _startRow, 6, 7, "G");
                    _ws.Cells["I" + _startRow].Value = item.wFollowByName;
                    FormatDtl(_ws, _startRow, 8, 8, "I");


                    _startRow++;
                }

                //推薦詳述
                _startRow++;
                _ws.Cells["B" + _startRow].Value = Lang.txtPart7_RecommendDesc;
                FormatHeader(_ws, _startRow);
                _startRow++;

                foreach (var item in GetEAgentMDOtherInfoLst.Where(x => x.wCategory == "DESC").OrderBy(x => x.wSeq)) {
                    _ws.Cells["B" + _startRow].Value = item.wDetailRemark;
                    // FormatDtl2(_ws, _startRow, 1, 8, "B");
                    int rowCount = 1 + item.wDetailRemark.Split(new string[] { "\n" }, StringSplitOptions.None).Length - 1;

                    _ws.Cells["B" + _startRow].Row.Height = rowCount * (rowCount > 1 ? 340 : 400);
                    FormatDtl2(_ws, _startRow, 1, 8, "B", true); //fix multiple line
                    _startRow++;
                }

                if (pIsPDF == "N") {
                    return ExportExcelStream(__excel);
                } else {

                    var printOptions = _ws.PrintOptions;
                    printOptions.HorizontalCentered = true;
                    printOptions.VerticalCentered = true;
                    printOptions.LeftMargin = 0;
                    printOptions.RightMargin = 0;
                    printOptions.TopMargin = 0;
                    printOptions.BottomMargin = 0;
                    printOptions.PaperType = PaperType.A4;
                    printOptions.UseStartPageNumber = false;

                    var ms = new MemoryStream();
                    Font font = new System.Drawing.Font("arial", 40);

                    Image img = DrawText(pUsrID, font, Color.DarkGray, Color.GhostWhite, 400, 600);

                    img.Save(ms, System.Drawing.Imaging.ImageFormat.Png);

                    return ExportPDF(__excel, ms.ToArray());
                }

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }
            return __streamArr;
        }

        private string Format10k(decimal pValue) {
            string _rtn = "";
            if (pValue != 0) {

                _rtn = (pValue / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
            }

            return _rtn;

        }

        private void FormatHeader(ExcelWorksheet ws, int _row) {


            //內容
            CellStyle _dtlStyle = new CellStyle {
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _dtlStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.White


            };


            _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(112, 48, 160), Color.Empty);
            ws.Cells["B" + (_row)].Style = _dtlStyle;
            ws.Cells.GetSubrangeAbsolute(_row - 1, 1, _row - 1, 8).Merged = true;



        }

        private void FormatSubHeader(ExcelWorksheet ws, int _row) {


            //內容
            CellStyle _dtlStyle = new CellStyle {
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _dtlStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 360,
                Weight = ExcelFont.BoldWeight,
                Color = Color.Black


            };

            ws.Cells.GetSubrangeAbsolute(_row - 1, 1, _row - 1, 8).Merged = true;
            _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(204, 192, 218), Color.Empty);
            _dtlStyle.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
            ws.Cells["B" + (_row)].Style = _dtlStyle;



        }

        private void FormatColumnHeader(ExcelWorksheet ws, int _row, int fromCol, int toCol, string _cell) {

            //內容
            CellStyle _dtlStyle = new CellStyle {
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240,
                Weight = ExcelFont.BoldWeight,
                Color = Color.Black


            };

            ws.Cells.GetSubrangeAbsolute(_row - 1, fromCol, _row - 1, toCol).Merged = true;
            _dtlStyle.FillPattern.SetPattern(FillPatternStyle.Solid, Color.FromArgb(217, 217, 217), Color.Empty);
            _dtlStyle.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
            _dtlStyle.WrapText = true;
            ws.Cells[_cell + (_row)].Style = _dtlStyle;


        }

        private void FormatDtl(ExcelWorksheet ws, int _row, int fromCol, int toCol, string _cell) {

            //內容
            CellStyle _dtlStyle = new CellStyle {
                HorizontalAlignment = HorizontalAlignmentStyle.Center
            };
            _dtlStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240,
                Weight = ExcelFont.NormalWeight,
                Color = Color.Black


            };

            ws.Cells.GetSubrangeAbsolute(_row - 1, fromCol, _row - 1, toCol).Merged = true;
            _dtlStyle.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
            _dtlStyle.WrapText = true;
            ws.Cells[_cell + (_row)].Style = _dtlStyle;

        }

        private void FormatDtl2(ExcelWorksheet ws, int _row, int fromCol, int toCol, string _cell, bool pIsWraptext = true) {

            //內容
            CellStyle _dtlStyle = new CellStyle {
                HorizontalAlignment = HorizontalAlignmentStyle.Left
            };
            _dtlStyle.Font = new ExcelFont {
                Name = "微軟正黑體",
                Size = 240,
                Weight = ExcelFont.NormalWeight,
                Color = Color.Black


            };

            ws.Cells.GetSubrangeAbsolute(_row - 1, fromCol, _row - 1, toCol).Merged = true;
            _dtlStyle.Borders.SetBorders(MultipleBorders.Outside, Color.Black, LineStyle.Thin);
            _dtlStyle.WrapText = pIsWraptext;
            ws.Cells[_cell + (_row)].Style = _dtlStyle;

        }



        private static System.Drawing.Image DrawText(String text, System.Drawing.Font font, Color textColor, Color backColor, double height, double width) {

            //create a bitmap image with specified width and height

            Image img = new Bitmap((int)width, (int)height);

            Graphics drawing = Graphics.FromImage(img);

            //get the size of text

            SizeF textSize = drawing.MeasureString(text, font);

            //set rotation point

            drawing.TranslateTransform(((int)width - textSize.Width) / 2, ((int)height - textSize.Height) / 2);

            //rotate text

            drawing.RotateTransform(-45);

            //reset translate transform   

            drawing.TranslateTransform(-((int)width - textSize.Width) / 2, -((int)height - textSize.Height) / 2);

            //paint the background
            Color halfTransparentBack = Color.FromArgb(1, backColor.R, backColor.G, backColor.B);
            drawing.Clear(halfTransparentBack);

            //create a brush for the text
            Color halfTransparentText = Color.FromArgb(70, textColor.R, textColor.G, textColor.B);
            Brush textBrush = new SolidBrush(halfTransparentText);

            //draw text on the image at center position

            drawing.DrawString(text, font, textBrush, ((int)width - textSize.Width) / 2, ((int)height - textSize.Height) / 2);

            drawing.Save();

            return img;

        }

        private MemoryStream CropImage(BitmapImage pPhoto, double pMaxHeight, double pMaxWidth, ref double pRtnHeight, ref double pRtnWidth) {


            BitmapSource bitmapSource;

            using (MemoryStream outStream = new MemoryStream()) {
                BitmapEncoder enc = new BmpBitmapEncoder();
                enc.Frames.Add(BitmapFrame.Create(pPhoto));
                enc.Save(outStream);


                System.Drawing.Bitmap bitmap = new System.Drawing.Bitmap(new MemoryStream(Utils.ResampleJPG2(outStream.ToArray(), pMaxHeight, pMaxWidth)));


                int height = 320;
                int width = 280;
                Bitmap bmpCrop = bitmap.Clone(new Rectangle(0, 0, (bitmap.Width > width ? width : bitmap.Width), (bitmap.Height > height ? height : bitmap.Height)), bitmap.PixelFormat);

                pRtnHeight = (bitmap.Height > height ? height : bitmap.Height);
                pRtnWidth = (bitmap.Width > width ? width : bitmap.Width);

                bitmapSource = Imaging.CreateBitmapSourceFromHBitmap(
                         bmpCrop.GetHbitmap(),
                         IntPtr.Zero,
                         Int32Rect.Empty,
                         BitmapSizeOptions.FromEmptyOptions());

                JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                MemoryStream memoryStream = new MemoryStream();
                BitmapImage bImg = new BitmapImage();

                encoder.Frames.Add(BitmapFrame.Create(bitmapSource));
                encoder.Save(memoryStream);

                //memoryStream.Position = 0;
                //bImg.BeginInit();
                //bImg.StreamSource = memoryStream;
                //bImg.EndInit();

                // memoryStream.Close();
                return memoryStream;
            }
        }

    }


}

