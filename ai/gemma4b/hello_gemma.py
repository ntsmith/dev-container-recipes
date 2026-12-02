import ollama

def query_gemma(prompt: str, model: str = "gemma3:4b") -> None:
    """
    Sends a simple prompt to the Gemma model and prints the response.
    """
    print(f"--- Asking {model} ---")
    
    try:
        response = ollama.chat(model=model, messages=[
            {
                'role': 'user',
                'content': prompt,
            },
        ])
        
        content = response['message']['content']
        print(f"\nResponse:\n{content}")

    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    query_gemma("Write a haiku about coding.")