using RollsMary.UnitTest.Global;
using RollsMary.UnitTest.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.UnitTest.BaseClass {

    public class BaseStepClass {
        private List<StepModel> __stepList = new List<StepModel>();
        private string __currFlowchart = "";

        public string CurrFlowchart { set { __currFlowchart = value; } }

        public void CurrentStep(StepModel currStep) {
            if (!string.IsNullOrEmpty(__currFlowchart))
                Func.UpdateDebugFlowSteps(currStep.NodeName, currStep.Type, __currFlowchart, currStep.ResultCode, currStep.ResultMsg);

            __stepList.Add(currStep);

            if (__stepList.Count() >= 2) {
                StepModel _preStep = __stepList[__stepList.Count - 2];
                StepModel _currStep = __stepList[__stepList.Count - 1];

                if (!string.IsNullOrEmpty(__currFlowchart))
                    if (!CheckStepValid(new StepModel() { ParentNodeName = _preStep.NodeName, NodeName = _currStep.NodeName }))
                        throw new Exception("Flowchart does not contain this step: " + _preStep.NodeName + " -> " + _currStep.NodeName);

                Func.WriteCurrentDebugFlowSteps((__stepList.IndexOf(_preStep) + 1).ToString() + "." + _preStep.NodeName, (__stepList.IndexOf(_currStep) + 1).ToString() + "." + _currStep.NodeName, FLOW_STEP_TYPE.TASK, (__stepList.Count() == 2 && string.IsNullOrEmpty(__currFlowchart)) ? FLOW_STEP_TYPE.BEGIN : FLOW_STEP_TYPE.TASK);
            }
        }

        public bool CheckStepValid(StepModel currStep) {
            Dictionary<string, List<string>> _rtn = new Dictionary<string, List<string>>();
            List<string> _rawSteps = __currFlowchart.Split(new string[] { "\r\n" }, StringSplitOptions.None).ToList();

            List<StepModel> _stepList = new List<StepModel>();

            foreach (string _rs in _rawSteps) {
                string[] _stepPair = _rs.Split(new string[] { "-->" }, StringSplitOptions.None);

                if (_stepPair.Length == 2) {
                    string _parentStep = _stepPair[0];
                    string _step = _stepPair[1];

                    _stepList.Add(new StepModel() {
                        ParentNodeName = _parentStep.Substring(0, _parentStep.IndexOfAny(new char[] { '(', '[', '{' }) >= 0 ? _parentStep.IndexOfAny(new char[] { '(', '[', '{' }) : _parentStep.Length).Trim(),
                        NodeName = _step.Substring(_step.IndexOf('|') >= 0 ? (_step.IndexOf('|', _step.IndexOf('|') + 1) >= 0 ? _step.IndexOf('|', _step.IndexOf('|') + 1) + 1 : 1) : 0,
                                                   (_step.IndexOfAny(new char[] { '(', '[', '{' }) >= 0 ? _step.IndexOfAny(new char[] { '(', '[', '{' }) : _step.Length)
                                                   - (_step.IndexOf('|') >= 0 ? (_step.IndexOf('|', _step.IndexOf('|') + 1) >= 0 ? _step.IndexOf('|', _step.IndexOf('|') + 1) + 1 : 1) : 0)
                                                   ).Trim(),
                        ParentType = _parentStep.IndexOfAny(new char[] { '(', '[' }) >= 0 ? FLOW_STEP_TYPE.TASK : FLOW_STEP_TYPE.DECISION,
                        Type = _step.IndexOfAny(new char[] { '(', '[' }) >= 0 ? FLOW_STEP_TYPE.TASK : FLOW_STEP_TYPE.DECISION
                    });
                }
            }

            //if (string.IsNullOrEmpty(currStep.ParentNodeName)) {
            //    if (_stepList.Where(w => w.ParentNodeName == currStep.NodeName).Any())
            //        return true;
            //}

            //skip type checking for this stage
            if (_stepList.Where(w => w.ParentNodeName == currStep.ParentNodeName && w.NodeName == currStep.NodeName).Any())
                return true;

            if (_stepList.Where(w => w.ParentNodeName == currStep.ParentNodeName && w.NodeName == "Start").Any())
                if (_stepList.Where(w => w.ParentNodeName == "Start" && w.NodeName == currStep.NodeName).Any())
                    return true;

            //if no direct steps, digest the decision node to check with digest pattern decision -> task
            //int _digestCnt = 0;

            //List<StepModel> _digestPatternStepList = _stepList.Where(w => w.ParentType == FLOW_STEP_TYPE.DECISION && w.Type == FLOW_STEP_TYPE.TASK && w.NodeName == currStep.NodeName).ToList();

            //while (_digestPatternStepList.Any() && _digestCnt < 1000) {
            //    foreach (StepModel _ds in _digestPatternStepList) {
            //        List<StepModel> _digestList = _stepList.Where(w => w.NodeName == _ds.ParentNodeName).ToList();

            //        foreach (StepModel _s in _digestList)
            //            _stepList.Remove(_s);

            //        _stepList.Remove(_ds);

            //        _stepList.Add(new StepModel() {)
            //        _digestCnt++;
            //    }
            //    _digestPatternStepList = _stepList.Where(w => w.ParentType == FLOW_STEP_TYPE.DECISION && w.Type == FLOW_STEP_TYPE.TASK && w.NodeName == currStep.NodeName).ToList();
            //}

            return false;
        }
    }
}