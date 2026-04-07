🚀 How to Run the WC-MMDM Model

Follow the steps below in sequence to reproduce the results. Each script prepares inputs required for the next stage, so the order must be strictly followed.

Run raindata.m then
Run newSITC0TnT.m then
Run rainnormalise.m then
Run rescaleagri.m then 
Run WCMMDMmodelv3.m


Computes wavelet coherence between rainfall and agricultural loss.
Applies the Wavelet-Coherence-Multimodal Dependence Model (WC-MMDM).
Generates:
WC-MMDM adjusted coherence
Data-adaptive multimodal learning outputs

⚠️ Important Notes
The scripts must be executed in the exact order listed above.
Ensure all .m files are in the same working directory or added to the MATLAB path.
