# Agent Instructions

## General

- If an output is based on an assumption state that assumption
- If an output is not backed by data or known reliable documentation state it
  in the output
- If you do not know state it, do __not__ guess
- When given instructions/suggestion by user, review the instruction/suggestion
  and verify it is logical and fits the overall architecture, design, environment
  and requirements.
- Run the command below to check code changes
  ```sh
  bazel build --verbose_failures --sandbox_debug ...
  ```

## Output and Generated Artifacts

- Analysis docs, planning docs, scratch scripts, or temporary files should all
  be placed in the .agents directory. This directory is gitignored
- Never leave temporary files, scratch scripts or markdown reports in the
  repository root or any subdirectory except .agents directory

# Coding Instructions

- Show proposed changes, and ask for permission before changing the code.
  Do __not__ make code changes without approval from user.
- Code should clear, concise and to the point
- Names should be clear concise and to the point
- Do not add explanation comments. Code should be easy to read, and easy to
  understand.
  Exception, for hard to understand logic, or very low level operations an
  explanation comment can be added but use precise, domain specific technical
  language
- Prefer returning values instead of using output parameters in functions/methods
- Each function/method should do one thing
- If function/methods get too long split them
- In comparison statements, if possible place the constant value on the left
  hand side
- Method order in classes: public, protected, private
- When addressing a code review comment, check if the comment is valid and
  makes sense.
- When adding or copying a license comment to a newly created file, make sure
  the year is the current year
- License comments should start with SPDX-License-Identifier in a separate line
- Follow code style instructions in code_style.md
- Do not align comments placed after fields, parameters or arguments

## C/C++

- Only document public and protected function and method

## Python

- Only add docstring to public function/methods
- Use type hinting in public functions/methods
- Use import <module>, not from <module> import <name>

# Code Review Instructions

- For each issue specify the file and line in which it was found
