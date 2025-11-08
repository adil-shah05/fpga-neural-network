# train_export.py
import torch
import torch.nn as nn

# Define network: 4 inputs -> 2 outputs (single layer)
class Net(nn.Module):
    def __init__(self):
        super().__init__()
        self.fc = nn.Linear(4, 2)
    
    def forward(self, x):
        return self.fc(x)

# Training data
X = torch.tensor([
    [0.9, 0.1, 0.9, 0.1],  # Pattern A -> class 0
    [0.8, 0.2, 0.8, 0.2],
    [0.1, 0.9, 0.1, 0.9],  # Pattern B -> class 1
    [0.2, 0.8, 0.2, 0.8],
], dtype=torch.float32)

y = torch.tensor([0, 0, 1, 1], dtype=torch.long)

# Train
model = Net()
criterion = nn.CrossEntropyLoss()
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)

for epoch in range(300):
    outputs = model(X)
    loss = criterion(outputs, y)
    optimizer.zero_grad()
    loss.backward()
    optimizer.step()

# Convert weights to fixed-point
def to_fixed(val, scale=64):
    fixed = max(-128, min(127, int(round(val * scale))))
    # Handle negative numbers for Verilog
    if fixed < 0:
        return fixed + 256  # Convert to unsigned representation
    return fixed

weights = model.fc.weight.detach().numpy()
biases = model.fc.bias.detach().numpy()

# Generate Verilog
with open("weights.vh", "w") as f:
    # Neuron 0 weights
    for i in range(4):
        f.write(f"parameter signed [7:0] W0_{i} = 8'd{to_fixed(weights[0][i])};\n")
    f.write(f"parameter signed [7:0] B0 = 8'd{to_fixed(biases[0])};\n\n")
    
    # Neuron 1 weights
    for i in range(4):
        f.write(f"parameter signed [7:0] W1_{i} = 8'd{to_fixed(weights[1][i])};\n")
    f.write(f"parameter signed [7:0] B1 = 8'd{to_fixed(biases[1])};\n")

print("✓ Weights saved to weights.vh")