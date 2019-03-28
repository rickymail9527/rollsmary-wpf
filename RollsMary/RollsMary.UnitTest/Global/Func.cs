using RollsMary.UnitTest.Models;
using System;
using System.Configuration;
using System.IO;

namespace RollsMary.UnitTest.Global {

    public static class Func {

        public static string GetConfigValue(string name) {
            string _rtn = string.Empty;
            if (ConfigurationManager.AppSettings[name] != null) {
                _rtn = ConfigurationManager.AppSettings[name].ToString();
            }

            return _rtn;
        }

        public static string GetConnectionString(string key) {
            if (!string.IsNullOrEmpty(key) && ConfigurationManager.ConnectionStrings[key] != null) {
                return ConfigurationManager.ConnectionStrings[key].ConnectionString;
            }

            return "";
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

                using (StreamWriter _streamWriter = new StreamWriter(_path + "\\TestSteps.txt", currStepType != FLOW_STEP_TYPE.BEGIN)) {
                    _streamWriter.Flush();

                    if (_streamWriter.BaseStream.Length == 0) {
                        if (!string.IsNullOrEmpty(flowchart))
                            _streamWriter.WriteLine(flowchart);
                        else
                            _streamWriter.WriteLine("graph TD");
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

                using (StreamWriter _streamWriter = new StreamWriter(_path + "\\TestSteps.txt", currStepType != FLOW_STEP_TYPE.BEGIN)) {
                    if (_streamWriter.BaseStream.Length == 0)
                        _streamWriter.WriteLine("graph TD");

                    string _route = preStep + ((preStepType == FLOW_STEP_TYPE.BEGIN || preStepType == FLOW_STEP_TYPE.END) ? "(" : (preStepType == FLOW_STEP_TYPE.DECISION) ? "{" : "[")
                    + preStep
                    + ((preStepType == FLOW_STEP_TYPE.BEGIN || preStepType == FLOW_STEP_TYPE.END) ? ")" : (preStepType == FLOW_STEP_TYPE.DECISION) ? "}" : "]")
                    + "-->"
                    + currStep + ((currStepType == FLOW_STEP_TYPE.BEGIN || currStepType == FLOW_STEP_TYPE.END) ? "(" : (currStepType == FLOW_STEP_TYPE.DECISION) ? "{" : "[")
                    + currStep
                    + ((currStepType == FLOW_STEP_TYPE.BEGIN || currStepType == FLOW_STEP_TYPE.END) ? ")" : (currStepType == FLOW_STEP_TYPE.DECISION) ? "}" : "]");

                    _streamWriter.WriteLine(_route);
                }
            } catch (Exception ex) {
            }
        }

        public static String TestProcessID = "";
    }
}