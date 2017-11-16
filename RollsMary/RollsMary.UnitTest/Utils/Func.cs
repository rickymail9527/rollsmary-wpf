using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Data;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.UnitTest {
    public static class Func {
        public static List<T> DataTableToList<T>(this DataTable table) where T : class, new() {
            try {
                List<T> list = new List<T>();

                foreach (var row in table.AsEnumerable()) {
                    T obj = new T();

                    foreach (var prop in obj.GetType().GetProperties()) {
                        try {
                            PropertyInfo propertyInfo = obj.GetType().GetProperty(prop.Name);

                            Type _t = Nullable.GetUnderlyingType(propertyInfo.PropertyType) ?? propertyInfo.PropertyType;

                            if (row.Table.Columns.Contains(prop.Name)) {
                                object _safeValue = (row[prop.Name] == DBNull.Value) ? null : Convert.ChangeType(row[prop.Name], _t);
                                propertyInfo.SetValue(obj, _safeValue, null);
                            }
                        } catch {
                            continue;
                        }
                    }

                    list.Add(obj);
                }

                return list;
            } catch {
                return null;
            }
        }

        public static void UpdateDebugFlowSteps(string currStep, FLOW_STEP_TYPE currStepType, string flowchart, string resultCode, string resultMsg) {
            //Write step only in debug mode
            if (!System.Diagnostics.Debugger.IsAttached)
                return;

            try {
                string _path = AppDomain.CurrentDomain.BaseDirectory + "Results";
                bool _newDirectory = !Directory.Exists(_path);

                if (_newDirectory)
                    Directory.CreateDirectory(_path);

                string _allText = File.ReadAllText(_path + "\\TestSteps.txt");
                _allText = _allText.Replace("</div>", "");
                File.WriteAllText(_path + "\\TestSteps.txt", _allText);

                using (StreamWriter _streamWriter = new StreamWriter(_path + "\\TestSteps.txt", currStepType != FLOW_STEP_TYPE.BEGIN)) {
                    _streamWriter.Flush();

                    if (_streamWriter.BaseStream.Length == 0) {
                        if (!string.IsNullOrEmpty(flowchart))
                            _streamWriter.WriteLine(flowchart);
                        else {
                            _streamWriter.WriteLine("<div class=\"mermaid\">");
                            _streamWriter.WriteLine("graph TD");
                        }
                    }

                    //Update flowchart steps
                    string _route = "style " + currStep + " "
                        + (resultCode == "0" ? Constant.NODE_STYLE_SUCCESS : Constant.NODE_STYLE_FAILED);

                    _streamWriter.WriteLine(_route);

                    if (resultCode != "0") {
                        if (resultMsg != null) {
                            resultMsg = resultMsg.Replace("\"", "");
                            _streamWriter.WriteLine("error_case>" + resultCode + ": " + resultMsg + "]-.->" + currStep);

                            _streamWriter.WriteLine("style error_case " + Constant.NODE_ERROR_MSG);
                        }
                    }

                    _streamWriter.WriteLine("</div>");
                }
            } catch (Exception ex) {
            }
        }

        public static void WriteCurrentDebugFlowSteps(string preStep, string currStep, FLOW_STEP_TYPE preStepType, FLOW_STEP_TYPE currStepType) {
            //Write step only in debug mode
            if (!System.Diagnostics.Debugger.IsAttached)
                return;

            try {
                string _path = AppDomain.CurrentDomain.BaseDirectory + "Results";
                bool _newDirectory = !Directory.Exists(_path);

                if (_newDirectory)
                    Directory.CreateDirectory(_path);

                string _allText = File.ReadAllText(_path + "\\TestSteps.txt");
                _allText = _allText.Replace("</div>", "");
                File.WriteAllText(_path + "\\TestSteps.txt", _allText);

                using (StreamWriter _streamWriter = new StreamWriter(_path + "\\TestSteps.txt", currStepType != FLOW_STEP_TYPE.BEGIN)) {
                    if (_streamWriter.BaseStream.Length == 0) {
                        _streamWriter.WriteLine("<div class=\"mermaid\">");
                        _streamWriter.WriteLine("graph TD");                        
                    }

                    string _route = preStep + ((preStepType == FLOW_STEP_TYPE.BEGIN || preStepType == FLOW_STEP_TYPE.END) ? "(" : (preStepType == FLOW_STEP_TYPE.DECISION) ? "{" : "[")
                    + preStep
                    + ((preStepType == FLOW_STEP_TYPE.BEGIN || preStepType == FLOW_STEP_TYPE.END) ? ")" : (preStepType == FLOW_STEP_TYPE.DECISION) ? "}" : "]")
                    + "-->"
                    + currStep + ((currStepType == FLOW_STEP_TYPE.BEGIN || currStepType == FLOW_STEP_TYPE.END) ? "(" : (currStepType == FLOW_STEP_TYPE.DECISION) ? "{" : "[")
                    + currStep
                    + ((currStepType == FLOW_STEP_TYPE.BEGIN || currStepType == FLOW_STEP_TYPE.END) ? ")" : (currStepType == FLOW_STEP_TYPE.DECISION) ? "}" : "]");

                    _streamWriter.WriteLine(_route);

                    _streamWriter.WriteLine("</div>");
                }
            } catch (Exception ex) {
            }
        }

        public static Dictionary<string, Type> GetModelTypeStringList(Type type) {
            Dictionary<string, Type> _rtnDict = new Dictionary<string, Type>();
            PropertyInfo[] _properties = type.GetProperties();

            foreach (PropertyInfo _pi in _properties) {
                _rtnDict.Add(_pi.Name, _pi.PropertyType);
            }

            return _rtnDict;
        }

        public static List<string> CompareTypeToStoredProcedureResultSet(Dictionary<string, Type> typeDict, List<ResultSetModel> resultSetDataTable, List<string> ignoredColumnName) {
            List<string> _resultSetColList = resultSetDataTable.Select(s => s.wColumnName).ToList();
            List<string> _mismatchColList = typeDict.Keys.Select(s => s).Where(w => !_resultSetColList.Contains(w) && !ignoredColumnName.Contains(w)).ToList();

            return _mismatchColList;
        }
    }
}
