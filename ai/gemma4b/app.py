import streamlit as st
import ollama
import subprocess
import re
import time

st.set_page_config(page_title="Gemma 3 - Intel Arc Edition", page_icon="🤖", layout="wide")

# --- GPU MONITORING FUNCTION ---
def get_intel_gpu_stats():
    """Reads Intel GPU stats from the system."""
    try:
        # We query the sysfs for the Arc A370M (usually card1 or card2)
        # On your Dell 9530, the dGPU is typically at /sys/class/drm/card1/
        vram_used = int(open("/sys/class/drm/card1/device/mem_info_vram_used").read()) / (1024**2)
        vram_total = int(open("/sys/class/drm/card1/device/mem_info_vram_total").read()) / (1024**2)
        return vram_used, vram_total
    except:
        # Fallback if card1 isn't the Arc card
        return 0, 4096 

# --- SIDEBAR MONITOR ---
with st.sidebar:
    st.header("🎮 Hardware Monitor")
    vram_used, vram_total = get_intel_gpu_stats()
    
    st.metric("VRAM Usage", f"{vram_used:.0f} / {vram_total:.0f} MB")
    st.progress(min(vram_used / vram_total, 1.0))
    
    st.divider()
    st.info("Model: **Gemma 3 (4B)**")
    st.write("Using: `renderD129` (Arc A370M)")
    
    if st.button("Clear Chat History"):
        st.session_state.messages = []
        st.rerun()

# --- MAIN CHAT INTERFACE ---
st.title("🤖 Gemma 3 on Intel Arc")

if "messages" not in st.session_state:
    st.session_state.messages = []

for message in st.session_state.messages:
    with st.chat_message(message["role"]):
        st.markdown(message["content"])

if prompt := st.chat_input("Ask Gemma anything..."):
    st.session_state.messages.append({"role": "user", "content": prompt})
    with st.chat_message("user"):
        st.markdown(prompt)

    with st.chat_message("assistant"):
        response_placeholder = st.empty()
        full_response = ""
        
        # Stream from Ollama
        for chunk in ollama.chat(model='gemma3:4b', messages=st.session_state.messages, stream=True):
            full_response += chunk['message']['content']
            response_placeholder.markdown(full_response + "▌")
        
        response_placeholder.markdown(full_response)
    
    st.session_state.messages.append({"role": "assistant", "content": full_response})
    # Auto-refresh the sidebar stats after a generation
    st.rerun()