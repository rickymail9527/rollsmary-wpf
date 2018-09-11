using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data.Linq;
using System.IO;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class ExRoveCODReport : BaseExcelReport, IExcelReport {
        public ExRoveCODReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportExcelReport() {
            long pRowID;
            pRowID = Convert.ToInt64(__valCollect["pRowID"]);
            //pRowID = 10000000023062;
            long pUpdateUserRid = Convert.ToInt64(__valCollect["pUpdateUserRid"]);
            string _templatePath = __currDirectory + "ExcelTemplate\\RptRoveCODReport.xlsx";

            try {
                ReportInfo rptInfo = new ReportInfo();
                List<GetRoveIdentityResult> RoveIdentityLst = rptInfo.GetRoveIdentity(pRowID, pUpdateUserRid);

                GetRoveTranResult _rove = rptInfo.GetRoveTran(pRowID);
                GetRoveTranDtlResult _roveDtl = rptInfo.GetRoveTranDtl(pRowID);

                GetRoveIdentityResult _roveIdentity = RoveIdentityLst.Where(x => x.wType.Equals("AGENT")).FirstOrDefault();

                __excel = ExcelFile.Load(_templatePath);
                ExcelWorksheet _ws = __excel.Worksheets[0];
                //1. 參與實體
                _ws.Cells["E6"].Value = "新濠博亞 (澳門)股份有限公司";
                _ws.Cells["H7"].Value = _roveIdentity.wUserCName;
                _ws.Cells["E8"].Value = _roveIdentity.wUserTel;

                _ws.Cells["W6"].Value = _rove.wReportNo;
                _ws.Cells["V7"].Value = "新濠影滙 Studio City";
                _ws.Cells["V8"].Value = ((DateTime)_roveIdentity.wDate).ToString("dd/MM/yyyy");
                _ws.Cells["V9"].Value = "太陽城";

                //2.身份資料
                AddCheckBoxImg(_ws, (_rove.wHasThirdParty == 'Y'), 30, 10, false);
                AddCheckBoxImg(_ws, (_rove.wHasThirdParty == 'N'), 34, 10, false);
                string _wType = _rove.wHasThirdParty == 'Y' ? "PLAYER" : "AGENT";

                _roveIdentity = RoveIdentityLst.Where(x => x.wType.Equals(_wType)).FirstOrDefault();
                _ws.Cells["F12"].Value = _roveIdentity.wCName;
                _ws.Cells["H13"].Value = _roveIdentity.wMembershipNo;

                _ws.Cells["K14"].Value = _roveIdentity.wIDNo;
                _ws.Cells["F15"].Value = _roveIdentity.wBirthDate == null ? "" : _roveIdentity.wBirthDate.Value.ToString("dd/MM/yyyy");
                _ws.Cells["M15"].Value = _roveIdentity.wGender == 'M' ? "男" : "女";
                _ws.Cells["E16"].Value = _roveIdentity.wNationalityCName;
                _ws.Cells["M16"].Value = _roveIdentity.wBirthPlaceCName;

                _ws.Cells["E18"].Value = _roveIdentity.wCountryCName;
                _ws.Cells["L18"].Value = _roveIdentity.wProvince;
                _ws.Cells["P18"].Value = _roveIdentity.wCity;

                _ws.Cells["E19"].Value = _roveIdentity.wStreet;
                _ws.Cells["P19"].Value = _roveIdentity.wDoorNo;

                _ws.Cells["E20"].Value = _roveIdentity.wBuilding;
                _ws.Cells["L20"].Value = _roveIdentity.wFloor;
                _ws.Cells["P20"].Value = _roveIdentity.wFlat;

                switch (_roveIdentity.wProfessionType) {
                    case "10":
                        _ws.Cells["P23"].Value = _roveIdentity.wOccupation;
                        break;
                    case "20":
                        _ws.Cells["H25"].Value = _roveIdentity.wOccupation;
                        //_wsChk.Cells["B11"].Value = true;
                        break;
                    case "30":
                        break;
                    case "40":
                        _ws.Cells["G27"].Value = _roveIdentity.wOccupation;
                        //_wsChk.Cells["B12"].Value = true;
                        break;
                    case "50":
                        _ws.Cells["P25"].Value = _roveIdentity.wOccupation;
                        //_wsChk.Cells["B13"].Value = true;
                        break;
                    case "99":
                        _ws.Cells["P27"].Value = _roveIdentity.wOccupation;
                        //_wsChk.Cells["B14"].Value = true;
                        break;
                }

                AddCheckBoxImg(_ws, (_roveIdentity.wProfessionType == "20"), 2, 24, false);
                AddCheckBoxImg(_ws, (_roveIdentity.wProfessionType == "30"), 2, 22, false);
                AddCheckBoxImg(_ws, (_roveIdentity.wProfessionType == "40"), 2, 26, false);
                AddCheckBoxImg(_ws, (_roveIdentity.wProfessionType == "10"), 9, 22, false);
                AddCheckBoxImg(_ws, (_roveIdentity.wProfessionType == "50"), 9, 24, false);
                AddCheckBoxImg(_ws, (_roveIdentity.wProfessionType == "99"), 9, 26, false);

                if (_roveIdentity.wIDType == "ID") {
                    bool isMAC = false;
                    bool isHKG = false;
                    bool isCHN = false;
                    bool isOther = false;
                    switch (_roveIdentity.wIDIssuePlace) {
                        case "MAC":
                            isMAC = true;
                            break;
                        case "HKG":
                            isHKG = true;
                            break;
                        case "CHN":
                            isCHN = true;
                            break;
                        default:
                            isOther = true;
                            break;
                    }

                    AddCheckBoxImg(_ws, isMAC, 2, 29, false);
                    AddCheckBoxImg(_ws, isHKG, 7, 29, false);
                    AddCheckBoxImg(_ws, (_roveIdentity.wIDType == "PERMIT"), 13, 29, false);
                    AddCheckBoxImg(_ws, (_roveIdentity.wIDType == "PASSPORT"), 2, 30, false);
                    AddCheckBoxImg(_ws, isCHN, 4, 30, false);
                    AddCheckBoxImg(_ws, isOther, 10, 30, false);

                } else {

                    AddCheckBoxImg(_ws, (_roveIdentity.wIDType == "MOID"), 2, 29, false);
                    AddCheckBoxImg(_ws, (_roveIdentity.wIDType == "HKID"), 7, 29, false);
                    AddCheckBoxImg(_ws, (_roveIdentity.wIDType == "PERMIT"), 13, 29, false);
                    AddCheckBoxImg(_ws, (_roveIdentity.wIDType == "CNID"), 4, 30, false);
                    AddCheckBoxImg(_ws, (_roveIdentity.wIDType == "PASSPORT"), 2, 30, false);
                    AddCheckBoxImg(_ws, (_roveIdentity.wIDType == "OTHERS"), 10, 30, false);

                }

                //Add Attachment 
                if (_roveIdentity.wDocRowIdID != null && _roveIdentity.wDoc1.Length > 0) AddAttachment(__excel.Worksheets[1], _roveIdentity.wDoc1);
                if (_roveIdentity.wDocRowIdPassport != null && _roveIdentity.wDoc2.Length > 0) AddAttachment(__excel.Worksheets[2], _roveIdentity.wDoc2);

                //3.交易實際受益人
                if (_rove.wHasThirdParty == 'Y') {
                    _roveIdentity = RoveIdentityLst.Where(x => x.wType.Equals("AGENT")).FirstOrDefault();
                    _ws.Cells["W12"].Value = _roveIdentity.wCName;
                    _ws.Cells["Y13"].Value = _roveIdentity.wMembershipNo;

                    _ws.Cells["AC14"].Value = _roveIdentity.wIDNo;
                    _ws.Cells["W15"].Value = _roveIdentity.wBirthDate == null ? "" : _roveIdentity.wBirthDate.Value.ToString("dd/MM/yyyy");
                    _ws.Cells["AE15"].Value = _roveIdentity.wGender == 'M' ? "男" : "女";
                    _ws.Cells["V16"].Value = _roveIdentity.wNationalityCName;
                    _ws.Cells["AD16"].Value = _roveIdentity.wBirthPlaceCName;

                    _ws.Cells["V18"].Value = _roveIdentity.wCountryCName;
                    _ws.Cells["AC18"].Value = _roveIdentity.wProvince;
                    _ws.Cells["AH18"].Value = _roveIdentity.wCity;

                    _ws.Cells["V19"].Value = _roveIdentity.wStreet;
                    _ws.Cells["AH19"].Value = _roveIdentity.wDoorNo;

                    _ws.Cells["V20"].Value = _roveIdentity.wBuilding;
                    _ws.Cells["AC20"].Value = _roveIdentity.wFloor;
                    _ws.Cells["AH20"].Value = _roveIdentity.wFlat;

                    switch (_roveIdentity.wProfessionType) {
                        case "10":
                            _ws.Cells["AH23"].Value = _roveIdentity.wOccupation;
                            break;
                        case "20":
                            _ws.Cells["Y25"].Value = _roveIdentity.wOccupation;
                            //_wsChk.Cells["B11"].Value = true;
                            break;
                        case "30":
                            break;
                        case "40":
                            _ws.Cells["X27"].Value = _roveIdentity.wOccupation;
                            //_wsChk.Cells["B12"].Value = true;
                            break;
                        case "50":
                            _ws.Cells["AH25"].Value = _roveIdentity.wOccupation;
                            //_wsChk.Cells["B13"].Value = true;
                            break;
                        case "99":
                            _ws.Cells["AH27"].Value = _roveIdentity.wOccupation;
                            //_wsChk.Cells["B14"].Value = true;
                            break;
                    }

                    AddCheckBoxImg(_ws, (_roveIdentity.wProfessionType == "20"), 19, 24, false);
                    AddCheckBoxImg(_ws, (_roveIdentity.wProfessionType == "30"), 19, 22, false);
                    AddCheckBoxImg(_ws, (_roveIdentity.wProfessionType == "40"), 19, 26, false);
                    AddCheckBoxImg(_ws, (_roveIdentity.wProfessionType == "10"), 26, 22, false);
                    AddCheckBoxImg(_ws, (_roveIdentity.wProfessionType == "50"), 26, 24, false);
                    AddCheckBoxImg(_ws, (_roveIdentity.wProfessionType == "99"), 26, 26, false);

                    if (_roveIdentity.wIDType == "ID") {
                        bool isMAC = false;
                        bool isHKG = false;
                        bool isCHN = false;
                        bool isOther = false;
                        switch (_roveIdentity.wIDIssuePlace) {
                            case "MAC":
                                isMAC = true;
                                break;
                            case "HKG":
                                isHKG = true;
                                break;
                            case "CHN":
                                isCHN = true;
                                break;
                            default:
                                isOther = true;
                                break;
                        }

                        AddCheckBoxImg(_ws, isMAC, 19, 29, false);
                        AddCheckBoxImg(_ws, isHKG, 24, 29, false);
                        AddCheckBoxImg(_ws, (_roveIdentity.wIDType == "PERMIT"), 31, 29, false);
                        AddCheckBoxImg(_ws, (_roveIdentity.wIDType == "PASSPORT"), 19, 30, false);
                        AddCheckBoxImg(_ws, isCHN, 21, 30, false);
                        AddCheckBoxImg(_ws, isOther, 27, 30, false);

                    } else {

                        AddCheckBoxImg(_ws, (_roveIdentity.wIDType == "MOID"), 19, 29, false);
                        AddCheckBoxImg(_ws, (_roveIdentity.wIDType == "HKID"), 24, 29, false);
                        AddCheckBoxImg(_ws, (_roveIdentity.wIDType == "PERMIT"), 30, 29, false);
                        AddCheckBoxImg(_ws, (_roveIdentity.wIDType == "PASSPORT"), 19, 30, false);
                        AddCheckBoxImg(_ws, (_roveIdentity.wIDType == "CNID"), 21, 30, false);
                        AddCheckBoxImg(_ws, (_roveIdentity.wIDType == "OTHERS"), 27, 30, false);

                    }

                    //Add Attachment 
                    if (_roveIdentity.wDocRowIdID != null && _roveIdentity.wDoc1.Length > 0) AddAttachment(__excel.Worksheets[3], _roveIdentity.wDoc1);
                    if (_roveIdentity.wDocRowIdPassport != null && _roveIdentity.wDoc2.Length > 0) AddAttachment(__excel.Worksheets[4], _roveIdentity.wDoc2);
                } else {
                    AddCheckBoxImg(_ws, false, 19, 24, false);
                    AddCheckBoxImg(_ws, false, 19, 22, false);
                    AddCheckBoxImg(_ws, false, 19, 26, false);
                    AddCheckBoxImg(_ws, false, 26, 22, false);
                    AddCheckBoxImg(_ws, false, 26, 24, false);
                    AddCheckBoxImg(_ws, false, 26, 26, false);
                    AddCheckBoxImg(_ws, false, 19, 29, false);
                    AddCheckBoxImg(_ws, false, 24, 29, false);
                    AddCheckBoxImg(_ws, false, 30, 29, false);
                    AddCheckBoxImg(_ws, false, 19, 30, false);
                    AddCheckBoxImg(_ws, false, 21, 30, false);
                    AddCheckBoxImg(_ws, false, 27, 30, false);
                }

                //4.交易
                _ws.Cells["W34"].Value = _rove.wDate.ToString("dd/MM/yyyy");
                _ws.Cells["F34"].Value = "$" + _roveDtl.wAmountHKD.ToString("0");


                AddCheckBoxImg(_ws, (_rove.wSourceOfFund == "PROFIT"), 2, 35, false);
                AddCheckBoxImg(_ws, (_rove.wSourceOfFund == "INVESTMENT"), 10, 35, false);
                AddCheckBoxImg(_ws, (_rove.wSourceOfFund == "INCOME"), 19, 35, false);
                AddCheckBoxImg(_ws, (_rove.wSourceOfFund == "SAVING"), 27, 35, false);
                AddCheckBoxImg(_ws, (_rove.wSourceOfFund == "WIN"), 2, 36, false);
                AddCheckBoxImg(_ws, (_rove.wSourceOfFund == "IOU"), 10, 36, false);
                AddCheckBoxImg(_ws, (_rove.wSourceOfFund == "OTHER"), 19, 36, false);

                switch (_rove.wSourceOfFund) {
                    case "PROFIT":
                        _ws.Cells["H36"].Value = _roveDtl.wTranType;
                        break;
                    case "INVESTMENT":
                        _ws.Cells["O36"].Value = _roveDtl.wTranType;
                        break;
                    case "INCOME":
                        _ws.Cells["V36"].Value = _roveDtl.wTranType;
                        break;
                    case "SAVING":
                        _ws.Cells["AE36"].Value = _roveDtl.wTranType;
                        break;
                    case "WIN":
                        _ws.Cells["F37"].Value = _roveDtl.wTranType;
                        break;
                    case "IOU":
                        _ws.Cells["P37"].Value = _roveDtl.wTranType;
                        break;
                    case "OTHER":
                        _ws.Cells["X37"].Value = _roveDtl.wTranType;
                        break;
                }

                AddCheckBoxImg(_ws, (_roveDtl.wTenderType == "Cash"), 7, 38, false);
                AddCheckBoxImg(_ws, (_roveDtl.wTenderType == "Chips"), 10, 38, false);
                AddCheckBoxImg(_ws, (_roveDtl.wTenderType == "Chq"), 15, 38, false);
                AddCheckBoxImg(_ws, (_roveDtl.wTenderType == "TT"), 19, 38, false);
                AddCheckBoxImg(_ws, (_roveDtl.wTenderType == "Other"), 24, 38, false);

                //5.說明
                AddCheckBoxImg(_ws, (_roveDtl.wTranType == "A"), 2, 42, false);
                AddCheckBoxImg(_ws, (_roveDtl.wTranType == "B"), 2, 44, false);
                AddCheckBoxImg(_ws, (_roveDtl.wTranType == "D"), 2, 46, false);
                AddCheckBoxImg(_ws, (_roveDtl.wTranType == "E"), 2, 50, false);
                AddCheckBoxImg(_ws, (_roveDtl.wTranType == "K"), 19, 42, false);
                AddCheckBoxImg(_ws, (_roveDtl.wTranType == "L"), 19, 44, false);
                AddCheckBoxImg(_ws, (_roveDtl.wTranType == "N"), 19, 46, false);
                AddCheckBoxImg(_ws, (_roveDtl.wTranType == "O"), 19, 48, false);
                AddCheckBoxImg(_ws, (_roveDtl.wTranType == "P"), 19, 50, false);
                AddCheckBoxImg(_ws, (_roveDtl.wTranType == "Q"), 19, 52, false);

                switch (_roveDtl.wTranType) {
                    case "A":
                        _ws.Cells["N43"].Value = _roveDtl.wAmountHKD.ToString("0");
                        break;
                    case "B":
                        _ws.Cells["N45"].Value = _roveDtl.wAmountHKD.ToString("0");
                        break;
                    case "D":
                        _ws.Cells["N47"].Value = _roveDtl.wAmountHKD.ToString("0");
                        break;
                    case "E":
                        _ws.Cells["N51"].Value = _roveDtl.wAmountHKD.ToString("0");
                        break;
                    case "K":
                        _ws.Cells["AE43"].Value = _roveDtl.wAmountHKD.ToString("0");
                        break;
                    case "L":
                        _ws.Cells["AE45"].Value = _roveDtl.wAmountHKD.ToString("0");
                        break;
                    case "N":
                        _ws.Cells["AE47"].Value = _roveDtl.wAmountHKD.ToString("0");
                        break;
                    case "O":
                        _ws.Cells["AE49"].Value = _roveDtl.wAmountHKD.ToString("0");
                        break;
                    case "P":
                        _ws.Cells["AE51"].Value = _roveDtl.wAmountHKD.ToString("0");
                        break;
                    case "Q":
                        _ws.Cells["AE53"].Value = _roveDtl.wAmountHKD.ToString("0");
                        break;
                }

                var printOptions = _ws.PrintOptions;
                printOptions.HorizontalCentered = true;
                printOptions.LeftMargin = 0;
                printOptions.RightMargin = 0;
                printOptions.TopMargin = 0;
                printOptions.BottomMargin = 0;
                printOptions.PaperType = PaperType.A4;

                return ExportPDF(__excel);

            } catch (Exception ex) {
                AcsUtils.ExcelRptLogAndThrowException(ex.Message, ex);
            }


            return __streamArr;
        }

        private void AddCheckBoxImg(ExcelWorksheet pWS, bool isChecked, int col, int row, bool isGrey) {

            string _CheckBoxIMG = isGrey ? "Image\\RptRove_CheckBox_Grey.png" : "Image\\RptRove_CheckBox.png";
            string _CheckBoxCheckedIMG = isGrey ? "Image\\RptRove_CheckBox_Checked_Grey.png" : "Image\\RptRove_CheckBox_Checked.png";

            pWS.Pictures.Add(Path.Combine(__currDirectory, isChecked ? _CheckBoxCheckedIMG : _CheckBoxIMG), PositioningMode.Move, new AnchorCell(pWS.Columns[col], pWS.Rows[row], 50000, 30000), 10, 10);
        }


        private void AddAttachment(ExcelWorksheet pWS, Binary pAttachment) {
            MemoryStream _Attachment = new MemoryStream(pAttachment.ToArray());
            pWS.Pictures.Add(_Attachment, PositioningMode.MoveAndSize,
                new AnchorCell(pWS.Columns["C"], pWS.Rows[12], 0, 0),// 100, 80,
                ExcelPictureFormat.Jpeg);
        }
    }
}
