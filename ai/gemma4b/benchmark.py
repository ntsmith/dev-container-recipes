import ollama
import time

def benchmark_gemma(model_name="gemma3:4b"):
    prompt = "Explain the concept of quantum entanglement as if I am a high school student. Be detailed."
    
    print(f"--- Starting Benchmark for {model_name} ---")
    print(f"Targeting GPU: Intel Arc A370M (via Level Zero)\n")

    start_time = time.time()
    
    try:
        response = ollama.generate(model=model_name, prompt=prompt)
        
        end_time = time.time()
        
        # Data extraction
        duration = end_time - start_time
        tokens = response.get('eval_count', 0)
        tps = tokens / duration if duration > 0 else 0
        
        print(f"Response:\n{response['response'][:150]}...\n")
        print(f"--- Statistics ---")
        print(f"Total Tokens:      {tokens}")
        print(f"Total Time:        {duration:.2f} seconds")
        print(f"Tokens Per Second: {tps:.2f} TPS")
        print(f"------------------")
        
        if tps > 30:
            print("🚀 Result: Excellent (Full GPU Acceleration)")
        elif tps > 10:
            print("📈 Result: Good (Partial Acceleration or High Quantization)")
        else:
            print("🐢 Result: Slow (Likely running on CPU or System RAM)")

    except Exception as e:
        print(f"Error: {e}")
        print("\nMake sure to run 'ollama serve' and 'ollama pull gemma3:4b' first!")

if __name__ == "__main__":
    benchmark_gemma()