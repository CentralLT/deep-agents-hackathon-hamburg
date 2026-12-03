"""Optional, for the "Prove it works" track: put the tests and their expected tiers into a LangSmith
dataset, so you can run evaluations and compare experiments in LangSmith.

    uv run python make_dataset.py                        # dataset "complaint-desk" in your workspace
    uv run python make_dataset.py --name my-team-tests   # another name

One example per test folder: inputs {"test": <folder>}, reference outputs {"tiers": {complaint_id: tier}}.
How you run your agent on an example and score it is up to you; the functions in score.py use the
LangSmith code-evaluator signature. Docs: https://docs.langchain.com/langsmith/evaluate-llm-application
This creates a dataset in your own LangSmith workspace; delete it there when you no longer need it.
"""
import argparse
import sys

from langsmith import Client
from langsmith.schemas import ExampleCreate

from sandbox_setup import load_env
from score import EXPECTED, load_reference

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--name", default="complaint-desk", help="dataset name (default: complaint-desk)")
    args = parser.parse_args()
    load_env()
    client = Client()
    if client.has_dataset(dataset_name=args.name):
        sys.exit(f"A dataset named {args.name!r} already exists: use it, or pass --name for a new one.")
    tests = [p.stem for p in sorted(EXPECTED.glob("*.csv"))]
    dataset = client.create_dataset(args.name, description="Complaint desk tests with expected tiers")
    client.create_examples(dataset_id=dataset.id, examples=[
        ExampleCreate(inputs={"test": t}, reference_outputs=load_reference(t)) for t in tests])
    print(f"Created dataset {args.name!r} with {len(tests)} examples ({', '.join(tests)}).")
    print("Open it in LangSmith -> Datasets & Experiments.")
